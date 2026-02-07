# Sistema de Recomendacao de Musicas com Grafos Neo4j

Sistema de recomendacao de musicas que utiliza grafos **Neo4j** e **Cypher** para identificar padroes de escuta e sugerir novas faixas aos usuarios, incluindo algoritmos do **Graph Data Science (GDS)**.

## Modelo do Grafo

### Nos (Nodes)

| Label      | Propriedades Principais                                          | Descricao                  |
|------------|------------------------------------------------------------------|----------------------------|
| **User**   | userId, name, age, city, joinDate, scrobbles                    | Usuarios da plataforma     |
| **Track**  | trackId, title, duration, releaseYear, bpm, energy, valence     | Musicas/faixas             |
| **Artist** | artistId, name, country, formedYear, monthlyListeners           | Artistas/bandas            |
| **Genre**  | name                                                             | Generos musicais           |
| **Playlist** | playlistId, name, createdDate, isPublic                       | Playlists de usuarios      |

### Arestas (Relationships)

| Tipo              | De -> Para       | Propriedades              | Descricao                          |
|-------------------|------------------|---------------------------|------------------------------------|
| **LISTENED_TO**   | User -> Track    | playCount, lastPlayed, rating | Historico de escuta              |
| **LIKED**         | User -> Track    | date                      | Usuario curtiu a musica            |
| **FOLLOWS**       | User -> Artist   | since                     | Usuario segue o artista            |
| **FRIENDS_WITH**  | User <-> User    | since                     | Amizade entre usuarios             |
| **PERFORMED_BY**  | Track -> Artist  | -                         | Musica pertence ao artista         |
| **HAS_GENRE**     | Artist -> Genre  | -                         | Artista pertence ao genero         |
| **SIMILAR_TO**    | Artist <-> Artist| score                     | Similaridade entre artistas        |
| **IN_PLAYLIST**   | Track -> Playlist| position                  | Musica esta na playlist            |
| **CREATED**       | User -> Playlist | -                         | Usuario criou a playlist           |

### Diagrama do Modelo

```
  (User)---FRIENDS_WITH---(User)
    |  \                     |
    |   FOLLOWS          LISTENED_TO
    |    \                   |
    |   (Artist)---SIMILAR_TO---(Artist)
    |     |  \                    |
    |  HAS_GENRE            PERFORMED_BY
    |     |                      |
 LISTENED_TO  (Genre)         (Track)
    |                            |
    +---LIKED--->(Track)---IN_PLAYLIST--->(Playlist)
                                              |
                              CREATED<--------+
```

## Base de Dados

Dados inspirados em datasets como **Last.fm** e **AudioScrobbler**:

- **15 usuarios** com perfis musicais variados
- **20 artistas** internacionais e brasileiros
- **53 musicas** com atributos sonoros (energy, valence, bpm)
- **15 generos** musicais
- **8 playlists** tematicas
- **100+ relacionamentos** de escuta, curtidas, follows e amizades

## Estrutura dos Scripts

```
cypher/
  01_schema_e_dados.cypher     -> Schema, constraints e base de dados completa
  02_queries_recomendacao.cypher -> Consultas de recomendacao (Cypher puro)
  03_gds_algoritmos.cypher     -> Algoritmos GDS (PageRank, Similarity, etc.)
```

## Scripts Cypher

### Script 01 - Schema e Dados (`01_schema_e_dados.cypher`)

Cria toda a estrutura do grafo:
1. Constraints e indices
2. Nos: Genre, Artist, Track, User, Playlist
3. Arestas: HAS_GENRE, PERFORMED_BY, SIMILAR_TO, LISTENED_TO, LIKED, FOLLOWS, FRIENDS_WITH, IN_PLAYLIST, CREATED

### Script 02 - Queries de Recomendacao (`02_queries_recomendacao.cypher`)

Consultas Cypher organizadas em categorias:

| Secao | Tipo | Descricao |
|-------|------|-----------|
| **A** | Filtragem Colaborativa | "Quem ouviu X tambem ouviu Y", recomendacao via amigos |
| **B** | Baseada em Conteudo | Por genero, artistas similares, atributos sonoros |
| **C** | Hibrida | Score ponderado colaborativo + conteudo |
| **D** | Exploratoria | Perfil musical, artistas populares, Jaccard manual |
| **E** | Caminhos (Paths) | Shortest path, cadeias de descoberta, caminhos musicais |
| **F** | Playlists | Co-ocorrencia em playlists, playlists recomendadas |
| **G** | Metricas | Distribuicao de grau, generos populares, densidade |

### Script 03 - GDS Algoritmos (`03_gds_algoritmos.cypher`)

Algoritmos do Graph Data Science:

| # | Algoritmo | Aplicacao |
|---|-----------|-----------|
| **1** | **PageRank** | Artistas e musicas mais influentes na rede |
| **2** | **Node Similarity** | Similaridade Jaccard entre usuarios e tracks |
| **3** | **Community Detection** | Louvain e Label Propagation para clusters |
| **4.1** | **Betweenness Centrality** | Usuarios "ponte" entre comunidades |
| **4.2** | **Degree Centrality** | Usuarios mais conectados |
| **4.3** | **FastRP Embeddings** | Representacoes vetoriais de usuarios |
| **4.4** | **KNN** | K vizinhos mais proximos via embeddings |
| **5** | **Pipeline Completo** | Score multi-criterio combinando todos os sinais |

## Como Executar

### Pre-requisitos

- **Neo4j** 5.x+ (Community ou Enterprise)
- **Neo4j GDS Plugin** 2.x+ (para o Script 03)
- **Neo4j Browser** ou **Neo4j Desktop**

### Passo a Passo

1. **Instalar e iniciar o Neo4j**:
```bash
   docker run -d -p 7474:7474 -p 7687:7687 --name neo4j-musicas -e NEO4J_AUTH=neo4j/senha12345 -e NEO4J_apoc_export_file_enabled=true -e NEO4J_apoc_import_file_enabled=true -e NEO4J_apoc_import_file_use__neo4j__config=true -e NEO4J_PLUGINS='[\"apoc\", \"graph-data-science\"]' neo4j:2026.01
```

2. **Acessar o Neo4j Browser**: `http://localhost:7474`

3. **Executar os scripts na ordem**:
   - Primeiro: `01_schema_e_dados.cypher` (criar o grafo)
   - Depois: `02_queries_recomendacao.cypher` (consultas Cypher puro)
   - Por fim: `03_gds_algoritmos.cypher` (requer plugin GDS)

4. **Verificar a base de dados**:
   ```cypher
   // Contar nos por tipo
   MATCH (n) RETURN labels(n)[0] AS tipo, count(n) AS total ORDER BY tipo;

   // Contar arestas por tipo
   MATCH ()-[r]->() RETURN type(r) AS tipo, count(r) AS total ORDER BY tipo;
   ```

## Exemplos de Uso

### Recomendacao rapida para um usuario

```cypher
// Recomendar musicas para Lucas Silva baseado em usuarios similares
MATCH (u:User {name: 'Lucas Silva'})-[:LISTENED_TO]->(t:Track)<-[:LISTENED_TO]-(sim:User)
WHERE u <> sim
WITH u, sim, count(t) AS emComum ORDER BY emComum DESC LIMIT 5
MATCH (sim)-[lt:LISTENED_TO]->(rec:Track)-[:PERFORMED_BY]->(a:Artist)
WHERE NOT EXISTS { MATCH (u)-[:LISTENED_TO]->(rec) } AND lt.rating >= 4
RETURN rec.title AS musica, a.name AS artista, count(DISTINCT sim) AS votos
ORDER BY votos DESC LIMIT 5;
```

### Descobrir caminho musical entre dois usuarios

```cypher
MATCH path = shortestPath(
  (u1:User {name: 'Lucas Silva'})-[*..6]-(u2:User {name: 'Carlos Mendes'})
)
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS caminho;
```

### Encontrar a comunidade de um usuario

```cypher
MATCH (u:User {name: 'Lucas Silva'})
MATCH (membro:User) WHERE membro.community = u.community
RETURN collect(membro.name) AS comunidade;
```

## Algoritmos GDS Detalhados

### PageRank
Identifica os nos mais "importantes" no grafo. Um artista com PageRank alto e referenciado por muitos outros artistas na rede de similaridade. Uma musica com PageRank alto e ouvida por usuarios que ouvem muitas outras musicas relevantes.

### Node Similarity (Jaccard)
Calcula a similaridade entre dois nos com base nos vizinhos em comum. Dois usuarios sao similares se ouvem muitas musicas em comum. Duas musicas sao similares se sao ouvidas pelos mesmos usuarios.

### Community Detection (Louvain / Label Propagation)
Agrupa nos em comunidades naturais. Usuarios que ouvem musicas parecidas formam uma comunidade. Artistas do mesmo nicho musical formam clusters.

### FastRP + KNN
FastRP gera embeddings (vetores numericos) para cada no. KNN usa esses embeddings para encontrar os vizinhos mais proximos no espaco vetorial, capturando padroes que nao sao obvios pela estrutura do grafo.

## Tipos de Recomendacao Implementados

1. **Filtragem Colaborativa**: "Usuarios que ouviram X tambem ouviram Y"
2. **Baseada em Conteudo**: Genero, artistas similares, atributos sonoros
3. **Hibrida**: Combina colaborativa + conteudo com pesos
4. **Baseada em Comunidade**: Musicas populares no cluster do usuario
5. **Baseada em Caminhos**: Descoberta via grafos de similaridade
6. **Baseada em Playlists**: Co-ocorrencia em playlists
7. **Multi-criterio (GDS)**: Pipeline combinando PageRank + Similarity + Community + Embeddings

## Tecnologias

- **Neo4j 5.x** - Banco de dados de grafos
- **Cypher** - Linguagem de consulta
- **Neo4j GDS** - Biblioteca de algoritmos de grafos
- **Neo4j Browser** - Interface de visualizacao
