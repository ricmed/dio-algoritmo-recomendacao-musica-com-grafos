// ============================================================================
// SISTEMA DE RECOMENDACAO DE MUSICAS COM GRAFOS - Neo4j
// Script 03: Graph Data Science (GDS) - Algoritmos Avancados
// Requer: Neo4j GDS Plugin instalado
// ============================================================================

// ============================================================================
// NOTA: Antes de executar, certifique-se de que o plugin GDS esta instalado.
// Verifique com: RETURN gds.version()
// ============================================================================

// ============================================================================
// 1) PAGERANK - Identificar nos mais influentes no grafo
// ============================================================================

// ----------------------------------------------------------------------------
// 1.1) PageRank em Artistas (via SIMILAR_TO)
// Identifica os artistas mais "centrais" na rede de similaridade
// ----------------------------------------------------------------------------

// Criar projecao do grafo para artistas
CALL gds.graph.project(
  'artistas-similaridade',
  'Artist',
  {
    SIMILAR_TO: {
      orientation: 'UNDIRECTED',
      properties: ['score']
    }
  }
);

// Executar PageRank (modo stream para visualizar resultados)
CALL gds.pageRank.stream('artistas-similaridade', {
  maxIterations: 20,
  dampingFactor: 0.85,
  relationshipWeightProperty: 'score'
})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS artista, score
RETURN artista.name AS artista,
       artista.monthlyListeners AS ouvintes,
       round(score, 4) AS pageRank
ORDER BY pageRank DESC
LIMIT 10;

// Persistir PageRank como propriedade dos nos (modo write)
CALL gds.pageRank.write('artistas-similaridade', {
  maxIterations: 20,
  dampingFactor: 0.85,
  relationshipWeightProperty: 'score',
  writeProperty: 'pageRank'
})
YIELD nodePropertiesWritten, ranIterations;

// Limpar projecao
CALL gds.graph.drop('artistas-similaridade');

// ----------------------------------------------------------------------------
// 1.2) PageRank em Musicas (via co-escuta de usuarios)
// Cria um grafo bipartido User->Track e executa PageRank
// Musicas "mais importantes" = ouvidas por usuarios que ouvem muitas musicas
// ----------------------------------------------------------------------------

// Projecao bipartida User-Track
CALL gds.graph.project(
  'user-track-bipartido',
  ['User', 'Track'],
  {
    LISTENED_TO: {
      orientation: 'NATURAL',
      properties: ['playCount', 'rating']
    }
  }
);

// PageRank nas tracks via grafo bipartido
CALL gds.pageRank.stream('user-track-bipartido', {
  maxIterations: 20,
  dampingFactor: 0.85,
  relationshipWeightProperty: 'playCount'
})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS node, score
WHERE node:Track
MATCH (node)-[:PERFORMED_BY]->(a:Artist)
RETURN node.title AS musica,
       a.name AS artista,
       round(score, 4) AS pageRank
ORDER BY pageRank DESC
LIMIT 15;

// Persistir e limpar
CALL gds.pageRank.write('user-track-bipartido', {
  maxIterations: 20,
  dampingFactor: 0.85,
  relationshipWeightProperty: 'playCount',
  writeProperty: 'pageRank'
})
YIELD nodePropertiesWritten;

CALL gds.graph.drop('user-track-bipartido');

// ----------------------------------------------------------------------------
// 1.3) Recomendacao usando PageRank
// Recomenda musicas com alto PageRank que o usuario nao ouviu
// Priorizando generos favoritos
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(:Artist)-[:HAS_GENRE]->(g:Genre)
WITH u, collect(DISTINCT g.name) AS generosFavoritos
MATCH (rec:Track)-[:PERFORMED_BY]->(a:Artist)-[:HAS_GENRE]->(g:Genre)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
  AND g.name IN generosFavoritos
  AND rec.pageRank IS NOT NULL
RETURN rec.title AS musica,
       a.name AS artista,
       g.name AS genero,
       round(rec.pageRank, 4) AS pageRank
ORDER BY rec.pageRank DESC
LIMIT 10;


// ============================================================================
// 2) NODE SIMILARITY - Encontrar usuarios e musicas similares
// ============================================================================

// ----------------------------------------------------------------------------
// 2.1) Similaridade entre Usuarios (baseada em musicas ouvidas)
// Usa Jaccard Similarity nativa do GDS
// ----------------------------------------------------------------------------

// Projecao para similaridade de usuarios
CALL gds.graph.project(
  'user-similarity',
  ['User', 'Track'],
  {
    LISTENED_TO: {
      orientation: 'NATURAL'
    }
  }
);

// Calcular Node Similarity (Jaccard) entre usuarios
CALL gds.nodeSimilarity.stream('user-similarity', {
  topK: 5,
  similarityCutoff: 0.1
})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS user1, gds.util.asNode(node2) AS user2, similarity
WHERE user1:User AND user2:User
RETURN user1.name AS usuario1,
       user2.name AS usuario2,
       round(similarity, 4) AS similaridadeJaccard
ORDER BY similaridadeJaccard DESC
LIMIT 20;

// Persistir similaridade como relacionamentos
CALL gds.nodeSimilarity.write('user-similarity', {
  topK: 3,
  similarityCutoff: 0.15,
  writeRelationshipType: 'SIMILAR_TASTE',
  writeProperty: 'score'
})
YIELD nodesCompared, relationshipsWritten;

CALL gds.graph.drop('user-similarity');

// ----------------------------------------------------------------------------
// 2.2) Recomendacao via Node Similarity
// Agora que temos SIMILAR_TASTE, podemos recomendar diretamente
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[st:SIMILAR_TASTE]-(similar:User)
WITH u, similar, st.score AS similaridade
ORDER BY similaridade DESC
LIMIT 3
MATCH (similar)-[lt:LISTENED_TO]->(rec:Track)-[:PERFORMED_BY]->(a:Artist)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
  AND lt.rating >= 4
RETURN rec.title AS musica,
       a.name AS artista,
       similar.name AS recomendadoPor,
       round(similaridade, 3) AS similaridade,
       lt.rating AS rating
ORDER BY similaridade DESC, lt.rating DESC
LIMIT 10;

// ----------------------------------------------------------------------------
// 2.3) Similaridade entre Tracks (baseada em quem ouviu)
// Tracks ouvidas pelos mesmos usuarios sao similares
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'track-similarity',
  ['User', 'Track'],
  {
    LISTENED_TO: {
      orientation: 'REVERSE'
    }
  }
);

CALL gds.nodeSimilarity.stream('track-similarity', {
  topK: 5,
  similarityCutoff: 0.15
})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS track1, gds.util.asNode(node2) AS track2, similarity
WHERE track1:Track AND track2:Track
MATCH (track1)-[:PERFORMED_BY]->(a1:Artist)
MATCH (track2)-[:PERFORMED_BY]->(a2:Artist)
RETURN track1.title AS musica1,
       a1.name AS artista1,
       track2.title AS musica2,
       a2.name AS artista2,
       round(similarity, 4) AS similaridade
ORDER BY similaridade DESC
LIMIT 20;

// Persistir
CALL gds.nodeSimilarity.write('track-similarity', {
  topK: 3,
  similarityCutoff: 0.2,
  writeRelationshipType: 'SIMILAR_TRACK',
  writeProperty: 'score'
})
YIELD nodesCompared, relationshipsWritten;

CALL gds.graph.drop('track-similarity');

// ----------------------------------------------------------------------------
// 2.4) "Porque voce ouviu X, talvez goste de Y"
// Usa os relacionamentos SIMILAR_TRACK criados
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr002'})-[lt:LISTENED_TO]->(t:Track)-[st:SIMILAR_TRACK]-(rec:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
  AND lt.rating >= 4
MATCH (rec)-[:PERFORMED_BY]->(a:Artist)
RETURN t.title AS porqueVoceOuviu,
       rec.title AS recomendacao,
       a.name AS artista,
       round(st.score, 3) AS similaridade
ORDER BY similaridade DESC
LIMIT 10;


// ============================================================================
// 3) COMMUNITY DETECTION - Identificar comunidades/clusters
// ============================================================================

// ----------------------------------------------------------------------------
// 3.1) Louvain Community Detection em Usuarios
// Agrupa usuarios em comunidades baseado em padroes de escuta compartilhados
// Primeiro cria relacoes monopartidas USER-USER baseadas em co-escuta
// ----------------------------------------------------------------------------

// Criar relacoes de co-escuta ponderadas entre usuarios
// (grafo virtual para GDS)
MATCH (u1:User)-[lt1:LISTENED_TO]->(t:Track)<-[lt2:LISTENED_TO]-(u2:User)
WHERE id(u1) < id(u2)
WITH u1, u2, count(t) AS peso, collect(t.title) AS musicasComum
WHERE peso >= 2
MERGE (u1)-[co:CO_LISTENS {weight: peso}]->(u2)
SET co.tracks = musicasComum;

// Projecao para community detection
CALL gds.graph.project(
  'user-communities',
  'User',
  {
    CO_LISTENS: {
      orientation: 'UNDIRECTED',
      properties: ['weight']
    }
  }
);

// Louvain Community Detection
CALL gds.louvain.stream('user-communities', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS user, communityId
RETURN communityId AS comunidade,
       collect(user.name) AS membros,
       count(*) AS tamanho
ORDER BY tamanho DESC;

// Persistir comunidade como propriedade
CALL gds.louvain.write('user-communities', {
  relationshipWeightProperty: 'weight',
  writeProperty: 'community'
})
YIELD communityCount, modularity;

CALL gds.graph.drop('user-communities');

// ----------------------------------------------------------------------------
// 3.2) Recomendacao baseada em comunidade
// Recomendar musicas populares dentro da comunidade do usuario
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})
WITH u, u.community AS minhaComunidade
MATCH (membro:User)
WHERE membro.community = minhaComunidade AND membro <> u
MATCH (membro)-[lt:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(t) }
  AND lt.rating >= 4
RETURN t.title AS musica,
       a.name AS artista,
       count(DISTINCT membro) AS membrosComunidade,
       round(avg(lt.rating), 1) AS mediaRating,
       sum(lt.playCount) AS totalPlays
ORDER BY membrosComunidade DESC, mediaRating DESC
LIMIT 10;

// ----------------------------------------------------------------------------
// 3.3) Label Propagation - outra abordagem de community detection
// Mais rapida, util para grafos grandes
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'user-communities-lpa',
  'User',
  {
    CO_LISTENS: {
      orientation: 'UNDIRECTED',
      properties: ['weight']
    }
  }
);

CALL gds.labelPropagation.stream('user-communities-lpa', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS user, communityId
RETURN communityId AS comunidadeLPA,
       collect(user.name) AS membros,
       count(*) AS tamanho
ORDER BY tamanho DESC;

// Persistir
CALL gds.labelPropagation.write('user-communities-lpa', {
  relationshipWeightProperty: 'weight',
  writeProperty: 'communityLPA'
})
YIELD communityCount;

CALL gds.graph.drop('user-communities-lpa');

// ----------------------------------------------------------------------------
// 3.4) Community Detection em Artistas (por genero e similaridade)
// Identifica clusters naturais de artistas
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'artist-communities',
  'Artist',
  {
    SIMILAR_TO: {
      orientation: 'UNDIRECTED',
      properties: ['score']
    }
  }
);

CALL gds.louvain.stream('artist-communities', {
  relationshipWeightProperty: 'score'
})
YIELD nodeId, communityId
WITH gds.util.asNode(nodeId) AS artista, communityId
RETURN communityId AS comunidade,
       collect(artista.name) AS artistas,
       count(*) AS tamanho
ORDER BY tamanho DESC;

CALL gds.louvain.write('artist-communities', {
  relationshipWeightProperty: 'score',
  writeProperty: 'communityArtist'
})
YIELD communityCount;

CALL gds.graph.drop('artist-communities');


// ============================================================================
// 4) ALGORITMOS COMPLEMENTARES
// ============================================================================

// ----------------------------------------------------------------------------
// 4.1) Betweenness Centrality - Nos "ponte" entre comunidades
// Identifica usuarios/artistas que conectam diferentes grupos
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'user-betweenness',
  'User',
  {
    CO_LISTENS: {
      orientation: 'UNDIRECTED'
    },
    FRIENDS_WITH: {
      orientation: 'UNDIRECTED'
    }
  }
);

CALL gds.betweenness.stream('user-betweenness')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS user, score
RETURN user.name AS usuario,
       user.community AS comunidade,
       round(score, 2) AS betweenness
ORDER BY betweenness DESC
LIMIT 10;

CALL gds.betweenness.write('user-betweenness', {
  writeProperty: 'betweenness'
})
YIELD nodePropertiesWritten;

CALL gds.graph.drop('user-betweenness');

// ----------------------------------------------------------------------------
// 4.2) Degree Centrality - Nos mais conectados
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'user-degree',
  'User',
  {
    CO_LISTENS: {
      orientation: 'UNDIRECTED'
    }
  }
);

CALL gds.degree.stream('user-degree')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS user, score
RETURN user.name AS usuario,
       toInteger(score) AS grau
ORDER BY grau DESC;

CALL gds.graph.drop('user-degree');

// ----------------------------------------------------------------------------
// 4.3) FastRP (Fast Random Projection) - Embeddings de nos
// Cria representacoes vetoriais para calcular similaridade avancada
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'user-embeddings',
  ['User', 'Track'],
  {
    LISTENED_TO: {
      orientation: 'NATURAL',
      properties: ['playCount']
    }
  }
);

// Gerar embeddings com FastRP
CALL gds.fastRP.stream('user-embeddings', {
  embeddingDimension: 64,
  iterationWeights: [0.0, 1.0, 1.0, 0.8],
  relationshipWeightProperty: 'playCount'
})
YIELD nodeId, embedding
WITH gds.util.asNode(nodeId) AS node, embedding
WHERE node:User
RETURN node.name AS usuario,
       embedding[0..5] AS embeddingPreview
LIMIT 10;

// Persistir embeddings
CALL gds.fastRP.write('user-embeddings', {
  embeddingDimension: 64,
  iterationWeights: [0.0, 1.0, 1.0, 0.8],
  relationshipWeightProperty: 'playCount',
  writeProperty: 'embedding'
})
YIELD nodePropertiesWritten;

CALL gds.graph.drop('user-embeddings');

// ----------------------------------------------------------------------------
// 4.4) KNN (K-Nearest Neighbors) usando embeddings
// Encontra os K vizinhos mais proximos no espaco de embeddings
// ----------------------------------------------------------------------------

CALL gds.graph.project(
  'user-knn',
  {
    User: {
      properties: ['embedding']
    }
  },
  '*'
);

CALL gds.knn.stream('user-knn', {
  topK: 3,
  nodeProperties: ['embedding'],
  similarityCutoff: 0.5
})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS user1, gds.util.asNode(node2) AS user2, similarity
RETURN user1.name AS usuario1,
       user2.name AS usuario2,
       round(similarity, 4) AS similaridadeKNN
ORDER BY similaridadeKNN DESC
LIMIT 15;

CALL gds.graph.drop('user-knn');


// ============================================================================
// 5) PIPELINE COMPLETO DE RECOMENDACAO COM GDS
// ============================================================================

// ----------------------------------------------------------------------------
// 5.1) Recomendacao final combinando multiplos sinais
// Combina: PageRank + NodeSimilarity + Community + Embeddings
// ----------------------------------------------------------------------------

// Para um usuario especifico, gerar recomendacao multicritério
MATCH (u:User {userId: 'usr001'})
WITH u

// Encontrar usuarios da mesma comunidade
OPTIONAL MATCH (comMembro:User)
WHERE comMembro.community = u.community AND comMembro <> u

// Encontrar usuarios com gosto similar (SIMILAR_TASTE)
OPTIONAL MATCH (u)-[st:SIMILAR_TASTE]-(simUser:User)

// Coletar todos os usuarios relevantes
WITH u, 
     collect(DISTINCT comMembro) + collect(DISTINCT simUser) AS relevantUsers

UNWIND relevantUsers AS relUser
WITH u, relUser
WHERE relUser IS NOT NULL AND relUser <> u

// Musicas ouvidas por usuarios relevantes
MATCH (relUser)-[lt:LISTENED_TO]->(rec:Track)-[:PERFORMED_BY]->(a:Artist)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
  AND lt.rating >= 4

WITH u, rec, a,
     count(DISTINCT relUser) AS qtdRecomendadores,
     avg(lt.rating) AS avgRating,
     sum(lt.playCount) AS totalPlays,
     CASE WHEN rec.pageRank IS NOT NULL THEN rec.pageRank ELSE 0 END AS prScore

// Score final multi-criterio
WITH rec, a,
     qtdRecomendadores,
     avgRating,
     totalPlays,
     prScore,
     // Normalizar e combinar scores
     (qtdRecomendadores / 5.0) * 0.30 +            // 30% colaborativo
     (avgRating / 5.0) * 0.25 +                     // 25% qualidade (rating)
     (CASE WHEN prScore > 0 THEN prScore ELSE 0.1 END) * 0.20 +  // 20% PageRank
     (toFloat(totalPlays) / 500.0) * 0.15 +         // 15% popularidade
     0.10                                            // 10% bonus base
     AS scoreFinal

RETURN rec.title AS musica,
       a.name AS artista,
       qtdRecomendadores AS recomendadoPor,
       round(avgRating, 1) AS mediaRating,
       totalPlays,
       round(prScore, 4) AS pageRank,
       round(scoreFinal, 4) AS scoreRecomendacao
ORDER BY scoreFinal DESC
LIMIT 15;


// ============================================================================
// 6) LIMPEZA DE PROJECOES (caso necessario)
// ============================================================================

// Listar todas as projecoes existentes
// CALL gds.graph.list() YIELD graphName RETURN graphName;

// Dropar uma projecao especifica
// CALL gds.graph.drop('nome-da-projecao');

// Dropar todas as projecoes
// CALL gds.graph.list() YIELD graphName
// CALL gds.graph.drop(graphName) YIELD graphName AS dropped
// RETURN dropped;
