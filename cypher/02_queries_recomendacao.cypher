// ============================================================================
// SISTEMA DE RECOMENDACAO DE MUSICAS COM GRAFOS - Neo4j
// Script 02: Consultas Cypher para Recomendacoes Personalizadas
// ============================================================================

// ============================================================================
// A) RECOMENDACOES BASEADAS EM FILTRAGEM COLABORATIVA
// ============================================================================

// ----------------------------------------------------------------------------
// A.1) Usuarios que ouviram as mesmas musicas tambem ouviram...
// "Usuarios que ouviram X tambem ouviram Y"
// Recomenda musicas para usr001 (Lucas Silva) com base em usuarios similares
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(similar:User)
WHERE u <> similar
WITH u, similar, count(t) AS tracksEmComum
ORDER BY tracksEmComum DESC
LIMIT 5
MATCH (similar)-[lt:LISTENED_TO]->(rec:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
  AND lt.rating >= 4
RETURN rec.title AS musica,
       rec.trackId AS id,
       collect(DISTINCT similar.name) AS recomendadoPor,
       avg(lt.playCount) AS mediaPlays,
       count(DISTINCT similar) AS qtdUsuariosSimilares
ORDER BY qtdUsuariosSimilares DESC, mediaPlays DESC
LIMIT 10;

// ----------------------------------------------------------------------------
// A.2) Recomendacao baseada em amigos
// Musicas que os amigos de um usuario ouvem e ele ainda nao ouviu
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr002'})-[:FRIENDS_WITH]-(amigo:User)-[lt:LISTENED_TO]->(t:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(t) }
  AND lt.rating >= 4
WITH t, collect(DISTINCT amigo.name) AS amigos, avg(lt.playCount) AS mediaPlays, avg(lt.rating) AS mediaRating
RETURN t.title AS musica,
       amigos,
       round(mediaPlays, 1) AS mediaReproducoes,
       round(mediaRating, 1) AS mediaAvaliacao
ORDER BY size(amigos) DESC, mediaRating DESC
LIMIT 10;

// ============================================================================
// B) RECOMENDACOES BASEADAS EM CONTEUDO
// ============================================================================

// ----------------------------------------------------------------------------
// B.1) Musicas do mesmo genero que o usuario mais ouve
// Identifica os generos favoritos e recomenda musicas nao ouvidas desses generos
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[lt:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)-[:HAS_GENRE]->(g:Genre)
WITH u, g, sum(lt.playCount) AS totalPlays
ORDER BY totalPlays DESC
LIMIT 3
MATCH (g)<-[:HAS_GENRE]-(recArtist:Artist)<-[:PERFORMED_BY]-(recTrack:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(recTrack) }
RETURN g.name AS genero,
       recTrack.title AS musica,
       recArtist.name AS artista,
       recTrack.energy AS energia,
       recTrack.valence AS valencia
ORDER BY genero, recTrack.energy DESC
LIMIT 15;

// ----------------------------------------------------------------------------
// B.2) Musicas de artistas similares aos que o usuario segue
// Usa a relacao SIMILAR_TO entre artistas
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr004'})-[:FOLLOWS]->(a:Artist)-[sim:SIMILAR_TO]-(recArtist:Artist)
WHERE NOT EXISTS { MATCH (u)-[:FOLLOWS]->(recArtist) }
MATCH (recTrack:Track)-[:PERFORMED_BY]->(recArtist)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(recTrack) }
RETURN recArtist.name AS artista,
       recTrack.title AS musica,
       sim.score AS similaridade,
       a.name AS baseadoEm
ORDER BY sim.score DESC
LIMIT 10;

// ----------------------------------------------------------------------------
// B.3) Recomendacao por atributos sonoros (energy, valence, bpm)
// Encontra musicas com perfil sonoro similar as favoritas do usuario
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr006'})-[lt:LISTENED_TO]->(t:Track)
WHERE lt.rating >= 4
WITH u, avg(t.energy) AS avgEnergy, avg(t.valence) AS avgValence, avg(t.bpm) AS avgBpm
MATCH (rec:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
WITH rec, avgEnergy, avgValence, avgBpm,
     abs(rec.energy - avgEnergy) AS diffEnergy,
     abs(rec.valence - avgValence) AS diffValence,
     abs(rec.bpm - avgBpm) / 200.0 AS diffBpm
WITH rec,
     (1 - (diffEnergy * 0.4 + diffValence * 0.3 + diffBpm * 0.3)) AS similaridadeSonora
WHERE similaridadeSonora > 0.7
MATCH (rec)-[:PERFORMED_BY]->(a:Artist)
RETURN rec.title AS musica,
       a.name AS artista,
       round(similaridadeSonora, 3) AS similaridadeSonora,
       rec.energy AS energia,
       rec.valence AS valencia,
       rec.bpm AS bpm
ORDER BY similaridadeSonora DESC
LIMIT 10;

// ============================================================================
// C) RECOMENDACOES HIBRIDAS
// ============================================================================

// ----------------------------------------------------------------------------
// C.1) Score hibrido: combina filtragem colaborativa + conteudo
// Pontuacao ponderada considerando usuarios similares E generos favoritos
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(similar:User)
WHERE u <> similar
WITH u, similar, count(t) AS emComum
ORDER BY emComum DESC
LIMIT 10
MATCH (similar)-[lt:LISTENED_TO]->(rec:Track)-[:PERFORMED_BY]->(a:Artist)-[:HAS_GENRE]->(g:Genre)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) }
WITH u, rec, a, 
     collect(DISTINCT g.name) AS generos,
     count(DISTINCT similar) AS qtdSimilares,
     avg(lt.rating) AS avgRating,
     avg(lt.playCount) AS avgPlays
// Verificar se o genero esta nos favoritos do usuario
OPTIONAL MATCH (u)-[ult:LISTENED_TO]->(ut:Track)-[:PERFORMED_BY]->(:Artist)-[:HAS_GENRE]->(ug:Genre)
WHERE ug.name IN generos
WITH rec, a, generos, qtdSimilares, avgRating, avgPlays,
     CASE WHEN count(ug) > 0 THEN 1.0 ELSE 0.0 END AS generoMatch
WITH rec, a, generos,
     // Score colaborativo (0-1): baseado em quantos usuarios similares ouviram
     (qtdSimilares / 5.0) AS scoreColaborativo,
     // Score conteudo (0-1): baseado em genero e rating
     ((avgRating / 5.0) * 0.5 + generoMatch * 0.5) AS scoreConteudo
WITH rec, a, generos,
     // Score hibrido: 60% colaborativo + 40% conteudo
     (scoreColaborativo * 0.6 + scoreConteudo * 0.4) AS scoreHibrido
RETURN rec.title AS musica,
       a.name AS artista,
       generos,
       round(scoreHibrido, 3) AS scoreRecomendacao
ORDER BY scoreHibrido DESC
LIMIT 10;

// ============================================================================
// D) CONSULTAS EXPLORATORIAS E ANALISE DO GRAFO
// ============================================================================

// ----------------------------------------------------------------------------
// D.1) Perfil musical do usuario: generos mais ouvidos
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[lt:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)-[:HAS_GENRE]->(g:Genre)
RETURN u.name AS usuario,
       g.name AS genero,
       count(DISTINCT t) AS qtdMusicas,
       sum(lt.playCount) AS totalPlays,
       round(avg(lt.rating), 1) AS mediaRating
ORDER BY totalPlays DESC;

// ----------------------------------------------------------------------------
// D.2) Artistas mais populares (mais ouvidos por usuarios distintos)
// ----------------------------------------------------------------------------

MATCH (u:User)-[lt:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)
RETURN a.name AS artista,
       count(DISTINCT u) AS qtdUsuarios,
       sum(lt.playCount) AS totalPlays,
       round(avg(lt.rating), 1) AS mediaRating
ORDER BY qtdUsuarios DESC, totalPlays DESC
LIMIT 10;

// ----------------------------------------------------------------------------
// D.3) Musicas mais curtidas (LIKED)
// ----------------------------------------------------------------------------

MATCH (u:User)-[:LIKED]->(t:Track)-[:PERFORMED_BY]->(a:Artist)
RETURN t.title AS musica,
       a.name AS artista,
       count(u) AS qtdCurtidas
ORDER BY qtdCurtidas DESC
LIMIT 15;

// ----------------------------------------------------------------------------
// D.4) Usuarios com gostos mais similares (Jaccard manual)
// Indice de Jaccard = |A interseccao B| / |A uniao B|
// ----------------------------------------------------------------------------

MATCH (u1:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(u2:User)
WHERE u1 <> u2
WITH u1, u2, collect(t) AS emComum
MATCH (u1)-[:LISTENED_TO]->(t1:Track)
WITH u1, u2, emComum, collect(t1) AS tracksU1
MATCH (u2)-[:LISTENED_TO]->(t2:Track)
WITH u1, u2, emComum, tracksU1, collect(t2) AS tracksU2
WITH u1, u2,
     size(emComum) AS interseccao,
     size(apoc.coll.union(tracksU1, tracksU2)) AS uniao
RETURN u1.name AS usuario1,
       u2.name AS usuario2,
       interseccao,
       uniao,
       round(toFloat(interseccao) / uniao, 3) AS indiceJaccard
ORDER BY indiceJaccard DESC
LIMIT 10;

// Versao sem APOC (compatibilidade total):
MATCH (u1:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(u2:User)
WHERE u1 <> u2
WITH u1, u2, count(t) AS interseccao
MATCH (u1)-[:LISTENED_TO]->(t1:Track)
WITH u1, u2, interseccao, count(t1) AS totalU1
MATCH (u2)-[:LISTENED_TO]->(t2:Track)
WITH u1, u2, interseccao, totalU1, count(t2) AS totalU2
WITH u1, u2, interseccao, (totalU1 + totalU2 - interseccao) AS uniao
RETURN u1.name AS usuario1,
       u2.name AS usuario2,
       interseccao,
       uniao,
       round(toFloat(interseccao) / uniao, 3) AS indiceJaccard
ORDER BY indiceJaccard DESC
LIMIT 10;

// ============================================================================
// E) CONSULTAS DE CAMINHOS (PATHS)
// ============================================================================

// ----------------------------------------------------------------------------
// E.1) Caminho mais curto entre dois usuarios pelo grafo de musicas
// Como dois usuarios estao conectados musicalmente?
// ----------------------------------------------------------------------------

MATCH path = shortestPath(
  (u1:User {userId: 'usr001'})-[*..6]-(u2:User {userId: 'usr005'})
)
RETURN [n IN nodes(path) | 
  CASE 
    WHEN n:User THEN 'User: ' + n.name
    WHEN n:Track THEN 'Track: ' + n.title
    WHEN n:Artist THEN 'Artist: ' + n.name
    WHEN n:Genre THEN 'Genre: ' + n.name
    WHEN n:Playlist THEN 'Playlist: ' + n.name
    ELSE 'Unknown'
  END
] AS caminho,
length(path) AS distancia;

// ----------------------------------------------------------------------------
// E.2) Todos os caminhos entre dois usuarios (max 4 hops)
// Mostra diferentes conexoes musicais
// ----------------------------------------------------------------------------

MATCH path = allShortestPaths(
  (u1:User {userId: 'usr001'})-[*..4]-(u2:User {userId: 'usr009'})
)
RETURN [n IN nodes(path) | 
  CASE 
    WHEN n:User THEN 'User: ' + n.name
    WHEN n:Track THEN 'Track: ' + n.title
    WHEN n:Artist THEN 'Artist: ' + n.name
    ELSE labels(n)[0] + ': ' + coalesce(n.name, n.title, '')
  END
] AS caminho,
[r IN relationships(path) | type(r)] AS tiposRelacao,
length(path) AS distancia
LIMIT 10;

// ----------------------------------------------------------------------------
// E.3) Cadeia de descoberta musical
// Dado um artista, como chegar a outro artista via artistas similares?
// ----------------------------------------------------------------------------

MATCH path = shortestPath(
  (a1:Artist {name: 'Radiohead'})-[:SIMILAR_TO*..5]-(a2:Artist {name: 'Frank Ocean'})
)
RETURN [n IN nodes(path) | n.name] AS cadeiaArtistas,
       [r IN relationships(path) | r.score] AS scoresSimilaridade,
       length(path) AS grausSeparacao;

// ----------------------------------------------------------------------------
// E.4) Recomendacao por caminho: musicas a N hops de distancia
// Encontra musicas conectadas indiretamente ao usuario
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'})-[:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)
      -[:SIMILAR_TO]-(simArtist:Artist)<-[:PERFORMED_BY]-(recTrack:Track)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(recTrack) }
RETURN recTrack.title AS musica,
       simArtist.name AS artista,
       a.name AS viaArtista,
       t.title AS viaMusica
ORDER BY recTrack.title
LIMIT 15;

// ============================================================================
// F) ANALISE DE PLAYLISTS
// ============================================================================

// ----------------------------------------------------------------------------
// F.1) Playlists recomendadas com base no historico do usuario
// Playlists que contem musicas que o usuario ja ouviu e gostou
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr006'})-[lt:LISTENED_TO]->(t:Track)-[:IN_PLAYLIST]->(p:Playlist)
WHERE lt.rating >= 4
WITH u, p, count(t) AS tracksEmComum, collect(t.title) AS musicasEmComum
WHERE tracksEmComum >= 2
MATCH (newTrack:Track)-[:IN_PLAYLIST]->(p)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(newTrack) }
RETURN p.name AS playlist,
       tracksEmComum AS musicasQueVoceConhece,
       musicasEmComum,
       collect(newTrack.title) AS musicasParaDescobrir
ORDER BY tracksEmComum DESC;

// ----------------------------------------------------------------------------
// F.2) Co-ocorrencia em playlists para recomendacao
// Musicas que aparecem nas mesmas playlists das favoritas do usuario
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr007'})-[lt:LISTENED_TO]->(t:Track)-[:IN_PLAYLIST]->(p:Playlist)<-[:IN_PLAYLIST]-(coTrack:Track)
WHERE lt.rating >= 4
  AND t <> coTrack
  AND NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(coTrack) }
WITH coTrack, count(DISTINCT p) AS coOcorrencias, collect(DISTINCT p.name) AS playlists
MATCH (coTrack)-[:PERFORMED_BY]->(a:Artist)
RETURN coTrack.title AS musica,
       a.name AS artista,
       coOcorrencias,
       playlists
ORDER BY coOcorrencias DESC
LIMIT 10;

// ============================================================================
// G) METRICAS E ESTATISTICAS DO GRAFO
// ============================================================================

// ----------------------------------------------------------------------------
// G.1) Distribuicao de grau dos usuarios (quantas conexoes cada usuario tem)
// ----------------------------------------------------------------------------

MATCH (u:User)
OPTIONAL MATCH (u)-[lt:LISTENED_TO]->()
OPTIONAL MATCH (u)-[lk:LIKED]->()
OPTIONAL MATCH (u)-[f:FOLLOWS]->()
OPTIONAL MATCH (u)-[fr:FRIENDS_WITH]-()
RETURN u.name AS usuario,
       count(DISTINCT lt) AS musicasOuvidas,
       count(DISTINCT lk) AS musicasCurtidas,
       count(DISTINCT f) AS artistasSeguidos,
       count(DISTINCT fr) AS amigos,
       count(DISTINCT lt) + count(DISTINCT lk) + count(DISTINCT f) + count(DISTINCT fr) AS grauTotal
ORDER BY grauTotal DESC;

// ----------------------------------------------------------------------------
// G.2) Generos mais populares no grafo
// ----------------------------------------------------------------------------

MATCH (u:User)-[:LISTENED_TO]->(t:Track)-[:PERFORMED_BY]->(a:Artist)-[:HAS_GENRE]->(g:Genre)
RETURN g.name AS genero,
       count(DISTINCT u) AS qtdUsuarios,
       count(DISTINCT t) AS qtdMusicas,
       count(DISTINCT a) AS qtdArtistas
ORDER BY qtdUsuarios DESC;

// ----------------------------------------------------------------------------
// G.3) Densidade de conexoes entre usuarios
// Quantos pares de usuarios compartilham pelo menos N musicas
// ----------------------------------------------------------------------------

MATCH (u1:User)-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(u2:User)
WHERE id(u1) < id(u2)
WITH u1, u2, count(t) AS musicasEmComum
RETURN 
  CASE
    WHEN musicasEmComum >= 5 THEN '5+ musicas'
    WHEN musicasEmComum >= 3 THEN '3-4 musicas'
    WHEN musicasEmComum >= 1 THEN '1-2 musicas'
  END AS faixaSimilaridade,
  count(*) AS qtdPares
ORDER BY faixaSimilaridade;
