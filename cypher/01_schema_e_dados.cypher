// ============================================================================
// SISTEMA DE RECOMENDACAO DE MUSICAS COM GRAFOS - Neo4j
// Script 01: Schema, Constraints, Indices e Base de Dados de Exemplo
// Baseado em datasets Last.fm / AudioScrobbler
// ============================================================================

// ----------------------------------------------------------------------------
// 1. LIMPEZA (opcional - executar apenas se quiser resetar)
// ----------------------------------------------------------------------------
// MATCH (n) DETACH DELETE n;

// ----------------------------------------------------------------------------
// 2. CONSTRAINTS E INDICES
// ----------------------------------------------------------------------------

CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User) REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT artist_id_unique IF NOT EXISTS
FOR (a:Artist) REQUIRE a.artistId IS UNIQUE;

CREATE CONSTRAINT track_id_unique IF NOT EXISTS
FOR (t:Track) REQUIRE t.trackId IS UNIQUE;

CREATE CONSTRAINT genre_name_unique IF NOT EXISTS
FOR (g:Genre) REQUIRE g.name IS UNIQUE;

CREATE CONSTRAINT playlist_id_unique IF NOT EXISTS
FOR (p:Playlist) REQUIRE p.playlistId IS UNIQUE;

CREATE INDEX user_name_idx IF NOT EXISTS FOR (u:User) ON (u.name);
CREATE INDEX artist_name_idx IF NOT EXISTS FOR (a:Artist) ON (a.name);
CREATE INDEX track_title_idx IF NOT EXISTS FOR (t:Track) ON (t.title);

// ----------------------------------------------------------------------------
// 3. GENEROS MUSICAIS
// ----------------------------------------------------------------------------

CREATE (:Genre {name: 'Rock'})
CREATE (:Genre {name: 'Pop'})
CREATE (:Genre {name: 'Hip-Hop'})
CREATE (:Genre {name: 'Eletronica'})
CREATE (:Genre {name: 'Jazz'})
CREATE (:Genre {name: 'R&B'})
CREATE (:Genre {name: 'Indie'})
CREATE (:Genre {name: 'Metal'})
CREATE (:Genre {name: 'Sertanejo'})
CREATE (:Genre {name: 'MPB'})
CREATE (:Genre {name: 'Funk'})
CREATE (:Genre {name: 'Reggaeton'})
CREATE (:Genre {name: 'Classical'})
CREATE (:Genre {name: 'Blues'})
CREATE (:Genre {name: 'Country'});

// ----------------------------------------------------------------------------
// 4. ARTISTAS (inspirados em dados reais do Last.fm)
// ----------------------------------------------------------------------------

CREATE (:Artist {artistId: 'art001', name: 'Radiohead',       country: 'UK',     formedYear: 1985, monthlyListeners: 18500000})
CREATE (:Artist {artistId: 'art002', name: 'Daft Punk',       country: 'France', formedYear: 1993, monthlyListeners: 22000000})
CREATE (:Artist {artistId: 'art003', name: 'Kendrick Lamar',  country: 'US',     formedYear: 2004, monthlyListeners: 35000000})
CREATE (:Artist {artistId: 'art004', name: 'Arctic Monkeys',  country: 'UK',     formedYear: 2002, monthlyListeners: 28000000})
CREATE (:Artist {artistId: 'art005', name: 'Tame Impala',     country: 'AU',     formedYear: 2007, monthlyListeners: 20000000})
CREATE (:Artist {artistId: 'art006', name: 'The Weeknd',      country: 'Canada', formedYear: 2010, monthlyListeners: 45000000})
CREATE (:Artist {artistId: 'art007', name: 'Beyonce',         country: 'US',     formedYear: 1997, monthlyListeners: 40000000})
CREATE (:Artist {artistId: 'art008', name: 'Metallica',       country: 'US',     formedYear: 1981, monthlyListeners: 25000000})
CREATE (:Artist {artistId: 'art009', name: 'Miles Davis',     country: 'US',     formedYear: 1944, monthlyListeners: 8000000})
CREATE (:Artist {artistId: 'art010', name: 'Massive Attack',  country: 'UK',     formedYear: 1988, monthlyListeners: 6500000})
CREATE (:Artist {artistId: 'art011', name: 'Gorillaz',        country: 'UK',     formedYear: 1998, monthlyListeners: 19000000})
CREATE (:Artist {artistId: 'art012', name: 'Frank Ocean',     country: 'US',     formedYear: 2011, monthlyListeners: 16000000})
CREATE (:Artist {artistId: 'art013', name: 'Portishead',      country: 'UK',     formedYear: 1991, monthlyListeners: 5000000})
CREATE (:Artist {artistId: 'art014', name: 'Tyler The Creator',country: 'US',    formedYear: 2007, monthlyListeners: 22000000})
CREATE (:Artist {artistId: 'art015', name: 'Bjork',           country: 'Iceland',formedYear: 1977, monthlyListeners: 4500000})
CREATE (:Artist {artistId: 'art016', name: 'Childish Gambino', country: 'US',    formedYear: 2008, monthlyListeners: 15000000})
CREATE (:Artist {artistId: 'art017', name: 'Anitta',          country: 'BR',     formedYear: 2010, monthlyListeners: 30000000})
CREATE (:Artist {artistId: 'art018', name: 'Caetano Veloso',  country: 'BR',     formedYear: 1965, monthlyListeners: 5500000})
CREATE (:Artist {artistId: 'art019', name: 'Jorge Ben Jor',   country: 'BR',     formedYear: 1963, monthlyListeners: 4000000})
CREATE (:Artist {artistId: 'art020', name: 'Disclosure',      country: 'UK',     formedYear: 2010, monthlyListeners: 7000000});

// ----------------------------------------------------------------------------
// 5. MUSICAS / TRACKS
// ----------------------------------------------------------------------------

// Radiohead
CREATE (:Track {trackId: 'trk001', title: 'Creep',                  duration: 239, releaseYear: 1993, bpm: 92,  energy: 0.5,  valence: 0.2})
CREATE (:Track {trackId: 'trk002', title: 'Karma Police',           duration: 264, releaseYear: 1997, bpm: 75,  energy: 0.4,  valence: 0.25})
CREATE (:Track {trackId: 'trk003', title: 'Everything In Its Right Place', duration: 250, releaseYear: 2000, bpm: 126, energy: 0.55, valence: 0.3})

// Daft Punk
CREATE (:Track {trackId: 'trk004', title: 'Get Lucky',              duration: 369, releaseYear: 2013, bpm: 116, energy: 0.75, valence: 0.85})
CREATE (:Track {trackId: 'trk005', title: 'Around The World',       duration: 428, releaseYear: 1997, bpm: 121, energy: 0.8,  valence: 0.7})
CREATE (:Track {trackId: 'trk006', title: 'One More Time',          duration: 320, releaseYear: 2000, bpm: 123, energy: 0.85, valence: 0.9})

// Kendrick Lamar
CREATE (:Track {trackId: 'trk007', title: 'HUMBLE.',                duration: 177, releaseYear: 2017, bpm: 150, energy: 0.75, valence: 0.45})
CREATE (:Track {trackId: 'trk008', title: 'Alright',                duration: 219, releaseYear: 2015, bpm: 108, energy: 0.65, valence: 0.55})
CREATE (:Track {trackId: 'trk009', title: 'Swimming Pools',         duration: 313, releaseYear: 2012, bpm: 75,  energy: 0.6,  valence: 0.3})

// Arctic Monkeys
CREATE (:Track {trackId: 'trk010', title: 'Do I Wanna Know?',       duration: 272, releaseYear: 2013, bpm: 85,  energy: 0.55, valence: 0.35})
CREATE (:Track {trackId: 'trk011', title: 'R U Mine?',              duration: 200, releaseYear: 2012, bpm: 100, energy: 0.75, valence: 0.5})
CREATE (:Track {trackId: 'trk012', title: '505',                    duration: 253, releaseYear: 2007, bpm: 140, energy: 0.7,  valence: 0.4})

// Tame Impala
CREATE (:Track {trackId: 'trk013', title: 'The Less I Know The Better', duration: 218, releaseYear: 2015, bpm: 117, energy: 0.7, valence: 0.75})
CREATE (:Track {trackId: 'trk014', title: 'Let It Happen',          duration: 467, releaseYear: 2015, bpm: 119, energy: 0.6, valence: 0.5})
CREATE (:Track {trackId: 'trk015', title: 'Feels Like We Only Go Backwards', duration: 192, releaseYear: 2012, bpm: 107, energy: 0.45, valence: 0.4})

// The Weeknd
CREATE (:Track {trackId: 'trk016', title: 'Blinding Lights',        duration: 200, releaseYear: 2020, bpm: 171, energy: 0.8,  valence: 0.7})
CREATE (:Track {trackId: 'trk017', title: 'Starboy',                duration: 230, releaseYear: 2016, bpm: 186, energy: 0.6,  valence: 0.5})
CREATE (:Track {trackId: 'trk018', title: 'Save Your Tears',        duration: 215, releaseYear: 2020, bpm: 118, energy: 0.65, valence: 0.6})

// Beyonce
CREATE (:Track {trackId: 'trk019', title: 'Crazy In Love',          duration: 236, releaseYear: 2003, bpm: 100, energy: 0.85, valence: 0.75})
CREATE (:Track {trackId: 'trk020', title: 'Halo',                   duration: 261, releaseYear: 2008, bpm: 82,  energy: 0.5,  valence: 0.55})
CREATE (:Track {trackId: 'trk021', title: 'Formation',              duration: 227, releaseYear: 2016, bpm: 135, energy: 0.7,  valence: 0.6})

// Metallica
CREATE (:Track {trackId: 'trk022', title: 'Enter Sandman',          duration: 332, releaseYear: 1991, bpm: 123, energy: 0.9,  valence: 0.35})
CREATE (:Track {trackId: 'trk023', title: 'Nothing Else Matters',   duration: 388, releaseYear: 1991, bpm: 69,  energy: 0.35, valence: 0.25})
CREATE (:Track {trackId: 'trk024', title: 'Master Of Puppets',      duration: 515, releaseYear: 1986, bpm: 212, energy: 0.95, valence: 0.3})

// Miles Davis
CREATE (:Track {trackId: 'trk025', title: 'So What',                duration: 562, releaseYear: 1959, bpm: 136, energy: 0.35, valence: 0.45})
CREATE (:Track {trackId: 'trk026', title: 'Blue In Green',          duration: 338, releaseYear: 1959, bpm: 66,  energy: 0.15, valence: 0.2})
CREATE (:Track {trackId: 'trk027', title: 'All Blues',              duration: 694, releaseYear: 1959, bpm: 138, energy: 0.4,  valence: 0.5})

// Massive Attack
CREATE (:Track {trackId: 'trk028', title: 'Teardrop',               duration: 327, releaseYear: 1998, bpm: 80,  energy: 0.3,  valence: 0.2})
CREATE (:Track {trackId: 'trk029', title: 'Angel',                  duration: 379, releaseYear: 1998, bpm: 70,  energy: 0.45, valence: 0.15})
CREATE (:Track {trackId: 'trk030', title: 'Unfinished Sympathy',    duration: 305, releaseYear: 1991, bpm: 84,  energy: 0.5,  valence: 0.35})

// Gorillaz
CREATE (:Track {trackId: 'trk031', title: 'Feel Good Inc.',         duration: 221, releaseYear: 2005, bpm: 139, energy: 0.7,  valence: 0.55})
CREATE (:Track {trackId: 'trk032', title: 'Clint Eastwood',         duration: 341, releaseYear: 2001, bpm: 168, energy: 0.6,  valence: 0.5})
CREATE (:Track {trackId: 'trk033', title: 'On Melancholy Hill',     duration: 234, releaseYear: 2010, bpm: 120, energy: 0.45, valence: 0.65})

// Frank Ocean
CREATE (:Track {trackId: 'trk034', title: 'Thinkin Bout You',       duration: 220, releaseYear: 2012, bpm: 80,  energy: 0.35, valence: 0.4})
CREATE (:Track {trackId: 'trk035', title: 'Nights',                 duration: 306, releaseYear: 2016, bpm: 90,  energy: 0.5,  valence: 0.35})
CREATE (:Track {trackId: 'trk036', title: 'Pink + White',           duration: 193, releaseYear: 2016, bpm: 160, energy: 0.4,  valence: 0.55})

// Portishead
CREATE (:Track {trackId: 'trk037', title: 'Glory Box',              duration: 305, releaseYear: 1994, bpm: 72,  energy: 0.3,  valence: 0.2})
CREATE (:Track {trackId: 'trk038', title: 'Sour Times',             duration: 249, releaseYear: 1994, bpm: 76,  energy: 0.35, valence: 0.15})

// Tyler The Creator
CREATE (:Track {trackId: 'trk039', title: 'See You Again',          duration: 180, releaseYear: 2017, bpm: 80,  energy: 0.4,  valence: 0.65})
CREATE (:Track {trackId: 'trk040', title: 'EARFQUAKE',              duration: 190, releaseYear: 2019, bpm: 78,  energy: 0.45, valence: 0.6})
CREATE (:Track {trackId: 'trk041', title: 'NEW MAGIC WAND',        duration: 195, releaseYear: 2019, bpm: 150, energy: 0.8,  valence: 0.4})

// Childish Gambino
CREATE (:Track {trackId: 'trk042', title: 'Redbone',                duration: 327, releaseYear: 2016, bpm: 81,  energy: 0.35, valence: 0.55})
CREATE (:Track {trackId: 'trk043', title: 'This Is America',        duration: 225, releaseYear: 2018, bpm: 120, energy: 0.7,  valence: 0.45})

// Anitta
CREATE (:Track {trackId: 'trk044', title: 'Envolver',               duration: 185, releaseYear: 2022, bpm: 95,  energy: 0.8,  valence: 0.75})
CREATE (:Track {trackId: 'trk045', title: 'Vai Malandra',           duration: 195, releaseYear: 2017, bpm: 130, energy: 0.85, valence: 0.8})

// Caetano Veloso
CREATE (:Track {trackId: 'trk046', title: 'Sozinho',                duration: 230, releaseYear: 1998, bpm: 90,  energy: 0.4,  valence: 0.5})
CREATE (:Track {trackId: 'trk047', title: 'Leaozinho',              duration: 180, releaseYear: 1977, bpm: 95,  energy: 0.45, valence: 0.65})

// Jorge Ben Jor
CREATE (:Track {trackId: 'trk048', title: 'Mas Que Nada',           duration: 175, releaseYear: 1963, bpm: 130, energy: 0.75, valence: 0.85})
CREATE (:Track {trackId: 'trk049', title: 'Taj Mahal',              duration: 210, releaseYear: 1972, bpm: 120, energy: 0.7,  valence: 0.8})

// Disclosure
CREATE (:Track {trackId: 'trk050', title: 'Latch',                  duration: 257, releaseYear: 2012, bpm: 122, energy: 0.7,  valence: 0.75})
CREATE (:Track {trackId: 'trk051', title: 'White Noise',            duration: 256, releaseYear: 2013, bpm: 125, energy: 0.75, valence: 0.65})

// Bjork
CREATE (:Track {trackId: 'trk052', title: 'Hyperballad',            duration: 300, releaseYear: 1995, bpm: 132, energy: 0.65, valence: 0.5})
CREATE (:Track {trackId: 'trk053', title: 'Army Of Me',             duration: 224, releaseYear: 1995, bpm: 105, energy: 0.7,  valence: 0.3});

// ----------------------------------------------------------------------------
// 6. USUARIOS (perfis inspirados em dados Last.fm)
// ----------------------------------------------------------------------------

CREATE (:User {userId: 'usr001', name: 'Lucas Silva',      age: 28, city: 'Sao Paulo',     joinDate: date('2018-03-15'), scrobbles: 45230})
CREATE (:User {userId: 'usr002', name: 'Maria Costa',      age: 24, city: 'Rio de Janeiro', joinDate: date('2019-07-22'), scrobbles: 32100})
CREATE (:User {userId: 'usr003', name: 'Pedro Almeida',    age: 31, city: 'Belo Horizonte', joinDate: date('2017-01-10'), scrobbles: 67800})
CREATE (:User {userId: 'usr004', name: 'Ana Oliveira',     age: 22, city: 'Curitiba',       joinDate: date('2020-11-05'), scrobbles: 18500})
CREATE (:User {userId: 'usr005', name: 'Carlos Mendes',    age: 35, city: 'Porto Alegre',   joinDate: date('2016-06-30'), scrobbles: 89400})
CREATE (:User {userId: 'usr006', name: 'Julia Santos',     age: 27, city: 'Salvador',       joinDate: date('2019-02-14'), scrobbles: 28700})
CREATE (:User {userId: 'usr007', name: 'Rafael Lima',      age: 29, city: 'Brasilia',       joinDate: date('2018-09-01'), scrobbles: 51300})
CREATE (:User {userId: 'usr008', name: 'Beatriz Ferreira', age: 26, city: 'Recife',         joinDate: date('2020-04-18'), scrobbles: 22100})
CREATE (:User {userId: 'usr009', name: 'Thiago Rocha',     age: 33, city: 'Fortaleza',      joinDate: date('2017-12-25'), scrobbles: 73200})
CREATE (:User {userId: 'usr010', name: 'Camila Dias',      age: 21, city: 'Florianopolis',  joinDate: date('2021-01-03'), scrobbles: 12400})
CREATE (:User {userId: 'usr011', name: 'Gustavo Ribeiro',  age: 30, city: 'Manaus',         joinDate: date('2018-05-20'), scrobbles: 41600})
CREATE (:User {userId: 'usr012', name: 'Fernanda Araujo',  age: 25, city: 'Goiania',        joinDate: date('2019-10-12'), scrobbles: 35800})
CREATE (:User {userId: 'usr013', name: 'Diego Martins',    age: 34, city: 'Campinas',       joinDate: date('2016-08-07'), scrobbles: 95100})
CREATE (:User {userId: 'usr014', name: 'Isabela Nunes',    age: 23, city: 'Vitoria',        joinDate: date('2020-06-29'), scrobbles: 19800})
CREATE (:User {userId: 'usr015', name: 'Matheus Cardoso',  age: 32, city: 'Belem',          joinDate: date('2017-04-15'), scrobbles: 58900});

// ----------------------------------------------------------------------------
// 7. PLAYLISTS
// ----------------------------------------------------------------------------

CREATE (:Playlist {playlistId: 'pls001', name: 'Chill Vibes',        createdDate: date('2023-01-15'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls002', name: 'Workout Mix',        createdDate: date('2023-03-20'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls003', name: 'Late Night Jazz',    createdDate: date('2022-11-08'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls004', name: 'Rock Classico',      createdDate: date('2023-06-01'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls005', name: 'Brazilian Grooves',  createdDate: date('2023-02-28'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls006', name: 'Electronic Journey', createdDate: date('2023-04-10'), isPublic: false})
CREATE (:Playlist {playlistId: 'pls007', name: 'R&B Soul',           createdDate: date('2023-07-14'), isPublic: true})
CREATE (:Playlist {playlistId: 'pls008', name: 'Indie Discoveries',  createdDate: date('2023-05-22'), isPublic: true});

// ----------------------------------------------------------------------------
// 8. RELACIONAMENTOS: ARTISTA -> GENERO (HAS_GENRE)
// ----------------------------------------------------------------------------

MATCH (a:Artist {artistId: 'art001'}), (g:Genre {name: 'Rock'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art001'}), (g:Genre {name: 'Indie'})      CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art002'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art002'}), (g:Genre {name: 'Pop'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art003'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art004'}), (g:Genre {name: 'Rock'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art004'}), (g:Genre {name: 'Indie'})      CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art005'}), (g:Genre {name: 'Indie'})      CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art005'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art006'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art006'}), (g:Genre {name: 'Pop'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art007'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art007'}), (g:Genre {name: 'Pop'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art008'}), (g:Genre {name: 'Metal'})      CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art008'}), (g:Genre {name: 'Rock'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art009'}), (g:Genre {name: 'Jazz'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art010'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art010'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art011'}), (g:Genre {name: 'Rock'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art011'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art011'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art012'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art012'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art013'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art014'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art014'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art015'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art015'}), (g:Genre {name: 'Pop'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art016'}), (g:Genre {name: 'Hip-Hop'})    CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art016'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art016'}), (g:Genre {name: 'Funk'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art017'}), (g:Genre {name: 'Pop'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art017'}), (g:Genre {name: 'Funk'})       CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art017'}), (g:Genre {name: 'Reggaeton'})  CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art018'}), (g:Genre {name: 'MPB'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art019'}), (g:Genre {name: 'MPB'})        CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art020'}), (g:Genre {name: 'Eletronica'}) CREATE (a)-[:HAS_GENRE]->(g);
MATCH (a:Artist {artistId: 'art020'}), (g:Genre {name: 'R&B'})        CREATE (a)-[:HAS_GENRE]->(g);

// ----------------------------------------------------------------------------
// 9. RELACIONAMENTOS: TRACK -> ARTISTA (PERFORMED_BY)
// ----------------------------------------------------------------------------

MATCH (t:Track {trackId: 'trk001'}), (a:Artist {artistId: 'art001'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk002'}), (a:Artist {artistId: 'art001'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk003'}), (a:Artist {artistId: 'art001'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk004'}), (a:Artist {artistId: 'art002'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk005'}), (a:Artist {artistId: 'art002'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk006'}), (a:Artist {artistId: 'art002'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk007'}), (a:Artist {artistId: 'art003'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk008'}), (a:Artist {artistId: 'art003'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk009'}), (a:Artist {artistId: 'art003'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk010'}), (a:Artist {artistId: 'art004'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk011'}), (a:Artist {artistId: 'art004'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk012'}), (a:Artist {artistId: 'art004'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk013'}), (a:Artist {artistId: 'art005'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk014'}), (a:Artist {artistId: 'art005'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk015'}), (a:Artist {artistId: 'art005'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk016'}), (a:Artist {artistId: 'art006'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk017'}), (a:Artist {artistId: 'art006'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk018'}), (a:Artist {artistId: 'art006'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk019'}), (a:Artist {artistId: 'art007'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk020'}), (a:Artist {artistId: 'art007'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk021'}), (a:Artist {artistId: 'art007'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk022'}), (a:Artist {artistId: 'art008'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk023'}), (a:Artist {artistId: 'art008'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk024'}), (a:Artist {artistId: 'art008'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk025'}), (a:Artist {artistId: 'art009'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk026'}), (a:Artist {artistId: 'art009'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk027'}), (a:Artist {artistId: 'art009'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk028'}), (a:Artist {artistId: 'art010'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk029'}), (a:Artist {artistId: 'art010'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk030'}), (a:Artist {artistId: 'art010'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk031'}), (a:Artist {artistId: 'art011'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk032'}), (a:Artist {artistId: 'art011'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk033'}), (a:Artist {artistId: 'art011'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk034'}), (a:Artist {artistId: 'art012'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk035'}), (a:Artist {artistId: 'art012'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk036'}), (a:Artist {artistId: 'art012'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk037'}), (a:Artist {artistId: 'art013'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk038'}), (a:Artist {artistId: 'art013'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk039'}), (a:Artist {artistId: 'art014'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk040'}), (a:Artist {artistId: 'art014'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk041'}), (a:Artist {artistId: 'art014'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk042'}), (a:Artist {artistId: 'art016'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk043'}), (a:Artist {artistId: 'art016'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk044'}), (a:Artist {artistId: 'art017'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk045'}), (a:Artist {artistId: 'art017'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk046'}), (a:Artist {artistId: 'art018'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk047'}), (a:Artist {artistId: 'art018'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk048'}), (a:Artist {artistId: 'art019'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk049'}), (a:Artist {artistId: 'art019'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk050'}), (a:Artist {artistId: 'art020'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk051'}), (a:Artist {artistId: 'art020'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk052'}), (a:Artist {artistId: 'art015'}) CREATE (t)-[:PERFORMED_BY]->(a);
MATCH (t:Track {trackId: 'trk053'}), (a:Artist {artistId: 'art015'}) CREATE (t)-[:PERFORMED_BY]->(a);

// ----------------------------------------------------------------------------
// 10. RELACIONAMENTOS: ARTISTAS SIMILARES (SIMILAR_TO)
// ----------------------------------------------------------------------------

MATCH (a1:Artist {artistId: 'art001'}), (a2:Artist {artistId: 'art004'}) CREATE (a1)-[:SIMILAR_TO {score: 0.85}]->(a2);
MATCH (a1:Artist {artistId: 'art001'}), (a2:Artist {artistId: 'art005'}) CREATE (a1)-[:SIMILAR_TO {score: 0.72}]->(a2);
MATCH (a1:Artist {artistId: 'art002'}), (a2:Artist {artistId: 'art020'}) CREATE (a1)-[:SIMILAR_TO {score: 0.78}]->(a2);
MATCH (a1:Artist {artistId: 'art002'}), (a2:Artist {artistId: 'art005'}) CREATE (a1)-[:SIMILAR_TO {score: 0.65}]->(a2);
MATCH (a1:Artist {artistId: 'art003'}), (a2:Artist {artistId: 'art014'}) CREATE (a1)-[:SIMILAR_TO {score: 0.80}]->(a2);
MATCH (a1:Artist {artistId: 'art003'}), (a2:Artist {artistId: 'art016'}) CREATE (a1)-[:SIMILAR_TO {score: 0.70}]->(a2);
MATCH (a1:Artist {artistId: 'art004'}), (a2:Artist {artistId: 'art011'}) CREATE (a1)-[:SIMILAR_TO {score: 0.68}]->(a2);
MATCH (a1:Artist {artistId: 'art005'}), (a2:Artist {artistId: 'art011'}) CREATE (a1)-[:SIMILAR_TO {score: 0.60}]->(a2);
MATCH (a1:Artist {artistId: 'art006'}), (a2:Artist {artistId: 'art012'}) CREATE (a1)-[:SIMILAR_TO {score: 0.75}]->(a2);
MATCH (a1:Artist {artistId: 'art006'}), (a2:Artist {artistId: 'art007'}) CREATE (a1)-[:SIMILAR_TO {score: 0.62}]->(a2);
MATCH (a1:Artist {artistId: 'art007'}), (a2:Artist {artistId: 'art017'}) CREATE (a1)-[:SIMILAR_TO {score: 0.55}]->(a2);
MATCH (a1:Artist {artistId: 'art009'}), (a2:Artist {artistId: 'art013'}) CREATE (a1)-[:SIMILAR_TO {score: 0.58}]->(a2);
MATCH (a1:Artist {artistId: 'art010'}), (a2:Artist {artistId: 'art013'}) CREATE (a1)-[:SIMILAR_TO {score: 0.82}]->(a2);
MATCH (a1:Artist {artistId: 'art010'}), (a2:Artist {artistId: 'art015'}) CREATE (a1)-[:SIMILAR_TO {score: 0.60}]->(a2);
MATCH (a1:Artist {artistId: 'art012'}), (a2:Artist {artistId: 'art014'}) CREATE (a1)-[:SIMILAR_TO {score: 0.73}]->(a2);
MATCH (a1:Artist {artistId: 'art012'}), (a2:Artist {artistId: 'art016'}) CREATE (a1)-[:SIMILAR_TO {score: 0.68}]->(a2);
MATCH (a1:Artist {artistId: 'art018'}), (a2:Artist {artistId: 'art019'}) CREATE (a1)-[:SIMILAR_TO {score: 0.88}]->(a2);
MATCH (a1:Artist {artistId: 'art014'}), (a2:Artist {artistId: 'art016'}) CREATE (a1)-[:SIMILAR_TO {score: 0.72}]->(a2);

// ----------------------------------------------------------------------------
// 11. RELACIONAMENTOS: USER -> LISTENED_TO -> Track (historico de escuta)
//     Propriedades: playCount, lastPlayed, rating (1-5)
// ----------------------------------------------------------------------------

// Lucas Silva - perfil: Rock/Indie/Eletronica
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk001'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2025-12-15T20:30:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk002'}) CREATE (u)-[:LISTENED_TO {playCount: 38,  lastPlayed: datetime('2025-12-14T18:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LISTENED_TO {playCount: 62,  lastPlayed: datetime('2026-01-02T22:15:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk011'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-28T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-05T10:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk031'}) CREATE (u)-[:LISTENED_TO {playCount: 28,  lastPlayed: datetime('2025-11-20T16:45:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LISTENED_TO {playCount: 20,  lastPlayed: datetime('2025-10-10T21:00:00'), rating: 3}]->(t);

// Maria Costa - perfil: Pop/R&B/Hip-Hop
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LISTENED_TO {playCount: 89,  lastPlayed: datetime('2026-01-07T19:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk017'}) CREATE (u)-[:LISTENED_TO {playCount: 52,  lastPlayed: datetime('2025-12-30T23:30:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk019'}) CREATE (u)-[:LISTENED_TO {playCount: 47,  lastPlayed: datetime('2025-12-25T17:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk020'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-11-15T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk034'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2026-01-03T12:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2026-01-06T15:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk007'}) CREATE (u)-[:LISTENED_TO {playCount: 33,  lastPlayed: datetime('2025-12-18T14:30:00'), rating: 4}]->(t);

// Pedro Almeida - perfil: Rock/Metal/Jazz (eclético)
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk022'}) CREATE (u)-[:LISTENED_TO {playCount: 120, lastPlayed: datetime('2026-01-07T21:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk023'}) CREATE (u)-[:LISTENED_TO {playCount: 95,  lastPlayed: datetime('2026-01-05T23:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk024'}) CREATE (u)-[:LISTENED_TO {playCount: 110, lastPlayed: datetime('2026-01-06T20:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk025'}) CREATE (u)-[:LISTENED_TO {playCount: 42,  lastPlayed: datetime('2025-12-20T22:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk026'}) CREATE (u)-[:LISTENED_TO {playCount: 38,  lastPlayed: datetime('2025-12-19T23:30:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk001'}) CREATE (u)-[:LISTENED_TO {playCount: 28,  lastPlayed: datetime('2025-11-10T18:00:00'), rating: 3}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-01T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk012'}) CREATE (u)-[:LISTENED_TO {playCount: 25,  lastPlayed: datetime('2025-11-25T21:00:00'), rating: 4}]->(t);

// Ana Oliveira - perfil: Indie/Eletronica
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LISTENED_TO {playCount: 70,  lastPlayed: datetime('2026-01-07T16:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk014'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-04T14:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk015'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2025-12-28T11:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk003'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-22T09:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk028'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-15T22:30:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk052'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-10T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk050'}) CREATE (u)-[:LISTENED_TO {playCount: 25,  lastPlayed: datetime('2025-11-28T19:00:00'), rating: 3}]->(t);

// Carlos Mendes - perfil: Jazz/Blues/MPB
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk025'}) CREATE (u)-[:LISTENED_TO {playCount: 150, lastPlayed: datetime('2026-01-07T22:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk026'}) CREATE (u)-[:LISTENED_TO {playCount: 130, lastPlayed: datetime('2026-01-06T23:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk027'}) CREATE (u)-[:LISTENED_TO {playCount: 110, lastPlayed: datetime('2026-01-05T21:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk046'}) CREATE (u)-[:LISTENED_TO {playCount: 85,  lastPlayed: datetime('2026-01-03T18:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk047'}) CREATE (u)-[:LISTENED_TO {playCount: 72,  lastPlayed: datetime('2025-12-30T17:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk048'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2025-12-25T15:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk049'}) CREATE (u)-[:LISTENED_TO {playCount: 58,  lastPlayed: datetime('2025-12-20T16:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk037'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-10T23:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk028'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-11-28T22:00:00'), rating: 3}]->(t);

// Julia Santos - perfil: Hip-Hop/R&B/Funk
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk007'}) CREATE (u)-[:LISTENED_TO {playCount: 78,  lastPlayed: datetime('2026-01-07T14:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk008'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-04T16:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk039'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-02T13:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk040'}) CREATE (u)-[:LISTENED_TO {playCount: 50,  lastPlayed: datetime('2025-12-30T15:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk042'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2025-12-28T18:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk043'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-20T17:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LISTENED_TO {playCount: 70,  lastPlayed: datetime('2026-01-06T20:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk045'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-01T22:00:00'), rating: 5}]->(t);

// Rafael Lima - perfil: Eletronica/Indie/Trip-Hop
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LISTENED_TO {playCount: 50,  lastPlayed: datetime('2026-01-05T21:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk005'}) CREATE (u)-[:LISTENED_TO {playCount: 42,  lastPlayed: datetime('2025-12-28T23:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk006'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2026-01-07T01:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk028'}) CREATE (u)-[:LISTENED_TO {playCount: 48,  lastPlayed: datetime('2026-01-03T23:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk029'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-20T22:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk050'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2026-01-01T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk051'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-15T19:00:00'), rating: 3}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk052'}) CREATE (u)-[:LISTENED_TO {playCount: 25,  lastPlayed: datetime('2025-12-01T22:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LISTENED_TO {playCount: 38,  lastPlayed: datetime('2025-12-22T14:00:00'), rating: 4}]->(t);

// Beatriz Ferreira - perfil: Pop/R&B
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LISTENED_TO {playCount: 75,  lastPlayed: datetime('2026-01-06T18:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk018'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-04T17:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk019'}) CREATE (u)-[:LISTENED_TO {playCount: 50,  lastPlayed: datetime('2025-12-30T15:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk020'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-02T12:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk034'}) CREATE (u)-[:LISTENED_TO {playCount: 42,  lastPlayed: datetime('2025-12-25T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk035'}) CREATE (u)-[:LISTENED_TO {playCount: 38,  lastPlayed: datetime('2025-12-18T21:00:00'), rating: 4}]->(t);

// Thiago Rocha - perfil: Rock/Metal/Indie
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk001'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2025-12-28T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk002'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2026-01-02T19:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LISTENED_TO {playCount: 80,  lastPlayed: datetime('2026-01-07T20:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk012'}) CREATE (u)-[:LISTENED_TO {playCount: 70,  lastPlayed: datetime('2026-01-05T22:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk022'}) CREATE (u)-[:LISTENED_TO {playCount: 90,  lastPlayed: datetime('2026-01-06T21:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk023'}) CREATE (u)-[:LISTENED_TO {playCount: 75,  lastPlayed: datetime('2026-01-03T23:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk024'}) CREATE (u)-[:LISTENED_TO {playCount: 85,  lastPlayed: datetime('2026-01-04T20:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk031'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-20T16:00:00'), rating: 4}]->(t);

// Camila Dias - perfil: Indie/Pop/Eletronica
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2026-01-07T12:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk014'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-30T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk033'}) CREATE (u)-[:LISTENED_TO {playCount: 25,  lastPlayed: datetime('2025-12-22T16:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2026-01-04T19:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk006'}) CREATE (u)-[:LISTENED_TO {playCount: 28,  lastPlayed: datetime('2025-12-25T21:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk039'}) CREATE (u)-[:LISTENED_TO {playCount: 20,  lastPlayed: datetime('2025-12-15T13:00:00'), rating: 3}]->(t);

// Gustavo Ribeiro - perfil: Eletronica/Rock
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-06T22:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk005'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-03T20:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk006'}) CREATE (u)-[:LISTENED_TO {playCount: 70,  lastPlayed: datetime('2026-01-07T00:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk003'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-20T18:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk031'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-28T15:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr011'}), (t:Track {trackId: 'trk050'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2026-01-01T23:00:00'), rating: 4}]->(t);

// Fernanda Araujo - perfil: R&B/Hip-Hop/Pop
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk034'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2026-01-07T15:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk035'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-04T17:30:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk036'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-30T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk039'}) CREATE (u)-[:LISTENED_TO {playCount: 50,  lastPlayed: datetime('2026-01-02T16:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk040'}) CREATE (u)-[:LISTENED_TO {playCount: 48,  lastPlayed: datetime('2025-12-28T19:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk042'}) CREATE (u)-[:LISTENED_TO {playCount: 38,  lastPlayed: datetime('2025-12-22T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LISTENED_TO {playCount: 42,  lastPlayed: datetime('2026-01-05T18:00:00'), rating: 4}]->(t);

// Diego Martins - perfil: Ecletico (muitos scrobbles)
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk001'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-11-15T18:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2025-12-10T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk007'}) CREATE (u)-[:LISTENED_TO {playCount: 48,  lastPlayed: datetime('2025-12-25T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-03T21:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LISTENED_TO {playCount: 70,  lastPlayed: datetime('2026-01-06T19:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk022'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2025-12-15T22:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk025'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-11-20T23:00:00'), rating: 3}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk034'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-05T15:00:00'), rating: 3}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk046'}) CREATE (u)-[:LISTENED_TO {playCount: 25,  lastPlayed: datetime('2025-11-01T17:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr013'}), (t:Track {trackId: 'trk048'}) CREATE (u)-[:LISTENED_TO {playCount: 28,  lastPlayed: datetime('2025-11-10T16:00:00'), rating: 4}]->(t);

// Isabela Nunes - perfil: Pop/Funk/Reggaeton
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-07T17:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk018'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2026-01-03T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk019'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-05T16:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk021'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-28T18:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LISTENED_TO {playCount: 80,  lastPlayed: datetime('2026-01-06T20:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk045'}) CREATE (u)-[:LISTENED_TO {playCount: 65,  lastPlayed: datetime('2026-01-02T22:00:00'), rating: 5}]->(t);

// Matheus Cardoso - perfil: Rock/Indie/MPB
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk001'}) CREATE (u)-[:LISTENED_TO {playCount: 50,  lastPlayed: datetime('2025-12-20T19:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk002'}) CREATE (u)-[:LISTENED_TO {playCount: 60,  lastPlayed: datetime('2026-01-01T18:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LISTENED_TO {playCount: 45,  lastPlayed: datetime('2025-12-28T20:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LISTENED_TO {playCount: 55,  lastPlayed: datetime('2026-01-04T15:00:00'), rating: 5}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk015'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-18T17:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk046'}) CREATE (u)-[:LISTENED_TO {playCount: 40,  lastPlayed: datetime('2025-12-25T16:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk047'}) CREATE (u)-[:LISTENED_TO {playCount: 35,  lastPlayed: datetime('2025-12-15T14:00:00'), rating: 4}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk048'}) CREATE (u)-[:LISTENED_TO {playCount: 30,  lastPlayed: datetime('2025-12-01T13:00:00'), rating: 4}]->(t);

// ----------------------------------------------------------------------------
// 12. RELACIONAMENTOS: USER -> LIKED -> Track
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LIKED {date: datetime('2026-01-02T22:20:00')}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LIKED {date: datetime('2026-01-05T10:35:00')}]->(t);
MATCH (u:User {userId: 'usr001'}), (t:Track {trackId: 'trk002'}) CREATE (u)-[:LIKED {date: datetime('2025-12-14T18:05:00')}]->(t);

MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T19:05:00')}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk019'}) CREATE (u)-[:LIKED {date: datetime('2025-12-25T17:10:00')}]->(t);
MATCH (u:User {userId: 'usr002'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T15:05:00')}]->(t);

MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk022'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T21:05:00')}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk023'}) CREATE (u)-[:LIKED {date: datetime('2026-01-05T23:05:00')}]->(t);
MATCH (u:User {userId: 'usr003'}), (t:Track {trackId: 'trk024'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T20:35:00')}]->(t);

MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T16:05:00')}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk014'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T14:35:00')}]->(t);
MATCH (u:User {userId: 'usr004'}), (t:Track {trackId: 'trk003'}) CREATE (u)-[:LIKED {date: datetime('2025-12-22T09:05:00')}]->(t);

MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk025'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T22:05:00')}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk026'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T23:05:00')}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk046'}) CREATE (u)-[:LIKED {date: datetime('2026-01-03T18:05:00')}]->(t);
MATCH (u:User {userId: 'usr005'}), (t:Track {trackId: 'trk048'}) CREATE (u)-[:LIKED {date: datetime('2025-12-25T15:05:00')}]->(t);

MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk007'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T14:05:00')}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk008'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T16:35:00')}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk040'}) CREATE (u)-[:LIKED {date: datetime('2025-12-30T15:05:00')}]->(t);
MATCH (u:User {userId: 'usr006'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T20:05:00')}]->(t);

MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LIKED {date: datetime('2026-01-05T21:05:00')}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk006'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T01:05:00')}]->(t);
MATCH (u:User {userId: 'usr007'}), (t:Track {trackId: 'trk028'}) CREATE (u)-[:LIKED {date: datetime('2026-01-03T23:35:00')}]->(t);

MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk016'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T18:05:00')}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk018'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T17:05:00')}]->(t);
MATCH (u:User {userId: 'usr008'}), (t:Track {trackId: 'trk020'}) CREATE (u)-[:LIKED {date: datetime('2026-01-02T12:05:00')}]->(t);

MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk010'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T20:05:00')}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk012'}) CREATE (u)-[:LIKED {date: datetime('2026-01-05T22:05:00')}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk022'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T21:05:00')}]->(t);
MATCH (u:User {userId: 'usr009'}), (t:Track {trackId: 'trk024'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T20:35:00')}]->(t);

MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T12:05:00')}]->(t);
MATCH (u:User {userId: 'usr010'}), (t:Track {trackId: 'trk004'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T19:05:00')}]->(t);

MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk034'}) CREATE (u)-[:LIKED {date: datetime('2026-01-07T15:05:00')}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk035'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T17:35:00')}]->(t);
MATCH (u:User {userId: 'usr012'}), (t:Track {trackId: 'trk039'}) CREATE (u)-[:LIKED {date: datetime('2026-01-02T16:05:00')}]->(t);

MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk044'}) CREATE (u)-[:LIKED {date: datetime('2026-01-06T20:05:00')}]->(t);
MATCH (u:User {userId: 'usr014'}), (t:Track {trackId: 'trk019'}) CREATE (u)-[:LIKED {date: datetime('2026-01-05T16:05:00')}]->(t);

MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk002'}) CREATE (u)-[:LIKED {date: datetime('2026-01-01T18:05:00')}]->(t);
MATCH (u:User {userId: 'usr015'}), (t:Track {trackId: 'trk013'}) CREATE (u)-[:LIKED {date: datetime('2026-01-04T15:05:00')}]->(t);

// ----------------------------------------------------------------------------
// 13. RELACIONAMENTOS: USER -> FOLLOWS -> Artist
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr001'}), (a:Artist {artistId: 'art001'}) CREATE (u)-[:FOLLOWS {since: date('2018-05-01')}]->(a);
MATCH (u:User {userId: 'usr001'}), (a:Artist {artistId: 'art004'}) CREATE (u)-[:FOLLOWS {since: date('2019-02-14')}]->(a);
MATCH (u:User {userId: 'usr001'}), (a:Artist {artistId: 'art005'}) CREATE (u)-[:FOLLOWS {since: date('2020-06-20')}]->(a);
MATCH (u:User {userId: 'usr001'}), (a:Artist {artistId: 'art011'}) CREATE (u)-[:FOLLOWS {since: date('2021-03-10')}]->(a);

MATCH (u:User {userId: 'usr002'}), (a:Artist {artistId: 'art006'}) CREATE (u)-[:FOLLOWS {since: date('2019-09-01')}]->(a);
MATCH (u:User {userId: 'usr002'}), (a:Artist {artistId: 'art007'}) CREATE (u)-[:FOLLOWS {since: date('2019-10-15')}]->(a);
MATCH (u:User {userId: 'usr002'}), (a:Artist {artistId: 'art017'}) CREATE (u)-[:FOLLOWS {since: date('2020-01-05')}]->(a);

MATCH (u:User {userId: 'usr003'}), (a:Artist {artistId: 'art008'}) CREATE (u)-[:FOLLOWS {since: date('2017-02-01')}]->(a);
MATCH (u:User {userId: 'usr003'}), (a:Artist {artistId: 'art009'}) CREATE (u)-[:FOLLOWS {since: date('2018-08-15')}]->(a);
MATCH (u:User {userId: 'usr003'}), (a:Artist {artistId: 'art004'}) CREATE (u)-[:FOLLOWS {since: date('2019-05-20')}]->(a);

MATCH (u:User {userId: 'usr004'}), (a:Artist {artistId: 'art005'}) CREATE (u)-[:FOLLOWS {since: date('2020-12-01')}]->(a);
MATCH (u:User {userId: 'usr004'}), (a:Artist {artistId: 'art001'}) CREATE (u)-[:FOLLOWS {since: date('2021-01-15')}]->(a);
MATCH (u:User {userId: 'usr004'}), (a:Artist {artistId: 'art010'}) CREATE (u)-[:FOLLOWS {since: date('2021-06-10')}]->(a);
MATCH (u:User {userId: 'usr004'}), (a:Artist {artistId: 'art015'}) CREATE (u)-[:FOLLOWS {since: date('2021-09-20')}]->(a);

MATCH (u:User {userId: 'usr005'}), (a:Artist {artistId: 'art009'}) CREATE (u)-[:FOLLOWS {since: date('2016-07-01')}]->(a);
MATCH (u:User {userId: 'usr005'}), (a:Artist {artistId: 'art018'}) CREATE (u)-[:FOLLOWS {since: date('2017-03-15')}]->(a);
MATCH (u:User {userId: 'usr005'}), (a:Artist {artistId: 'art019'}) CREATE (u)-[:FOLLOWS {since: date('2017-03-20')}]->(a);
MATCH (u:User {userId: 'usr005'}), (a:Artist {artistId: 'art013'}) CREATE (u)-[:FOLLOWS {since: date('2018-11-05')}]->(a);

MATCH (u:User {userId: 'usr006'}), (a:Artist {artistId: 'art003'}) CREATE (u)-[:FOLLOWS {since: date('2019-04-01')}]->(a);
MATCH (u:User {userId: 'usr006'}), (a:Artist {artistId: 'art014'}) CREATE (u)-[:FOLLOWS {since: date('2019-08-10')}]->(a);
MATCH (u:User {userId: 'usr006'}), (a:Artist {artistId: 'art016'}) CREATE (u)-[:FOLLOWS {since: date('2020-02-28')}]->(a);
MATCH (u:User {userId: 'usr006'}), (a:Artist {artistId: 'art017'}) CREATE (u)-[:FOLLOWS {since: date('2020-05-15')}]->(a);

MATCH (u:User {userId: 'usr007'}), (a:Artist {artistId: 'art002'}) CREATE (u)-[:FOLLOWS {since: date('2018-10-01')}]->(a);
MATCH (u:User {userId: 'usr007'}), (a:Artist {artistId: 'art010'}) CREATE (u)-[:FOLLOWS {since: date('2019-06-20')}]->(a);
MATCH (u:User {userId: 'usr007'}), (a:Artist {artistId: 'art020'}) CREATE (u)-[:FOLLOWS {since: date('2020-01-10')}]->(a);
MATCH (u:User {userId: 'usr007'}), (a:Artist {artistId: 'art005'}) CREATE (u)-[:FOLLOWS {since: date('2020-08-05')}]->(a);

MATCH (u:User {userId: 'usr008'}), (a:Artist {artistId: 'art006'}) CREATE (u)-[:FOLLOWS {since: date('2020-05-01')}]->(a);
MATCH (u:User {userId: 'usr008'}), (a:Artist {artistId: 'art007'}) CREATE (u)-[:FOLLOWS {since: date('2020-06-15')}]->(a);
MATCH (u:User {userId: 'usr008'}), (a:Artist {artistId: 'art012'}) CREATE (u)-[:FOLLOWS {since: date('2021-02-20')}]->(a);

MATCH (u:User {userId: 'usr009'}), (a:Artist {artistId: 'art001'}) CREATE (u)-[:FOLLOWS {since: date('2017-12-30')}]->(a);
MATCH (u:User {userId: 'usr009'}), (a:Artist {artistId: 'art004'}) CREATE (u)-[:FOLLOWS {since: date('2018-04-15')}]->(a);
MATCH (u:User {userId: 'usr009'}), (a:Artist {artistId: 'art008'}) CREATE (u)-[:FOLLOWS {since: date('2018-06-01')}]->(a);
MATCH (u:User {userId: 'usr009'}), (a:Artist {artistId: 'art011'}) CREATE (u)-[:FOLLOWS {since: date('2019-01-20')}]->(a);

MATCH (u:User {userId: 'usr010'}), (a:Artist {artistId: 'art005'}) CREATE (u)-[:FOLLOWS {since: date('2021-02-01')}]->(a);
MATCH (u:User {userId: 'usr010'}), (a:Artist {artistId: 'art002'}) CREATE (u)-[:FOLLOWS {since: date('2021-04-10')}]->(a);
MATCH (u:User {userId: 'usr010'}), (a:Artist {artistId: 'art014'}) CREATE (u)-[:FOLLOWS {since: date('2021-08-05')}]->(a);

MATCH (u:User {userId: 'usr011'}), (a:Artist {artistId: 'art002'}) CREATE (u)-[:FOLLOWS {since: date('2018-06-01')}]->(a);
MATCH (u:User {userId: 'usr011'}), (a:Artist {artistId: 'art011'}) CREATE (u)-[:FOLLOWS {since: date('2019-03-15')}]->(a);
MATCH (u:User {userId: 'usr011'}), (a:Artist {artistId: 'art020'}) CREATE (u)-[:FOLLOWS {since: date('2020-07-20')}]->(a);

MATCH (u:User {userId: 'usr012'}), (a:Artist {artistId: 'art012'}) CREATE (u)-[:FOLLOWS {since: date('2019-11-01')}]->(a);
MATCH (u:User {userId: 'usr012'}), (a:Artist {artistId: 'art014'}) CREATE (u)-[:FOLLOWS {since: date('2020-03-15')}]->(a);
MATCH (u:User {userId: 'usr012'}), (a:Artist {artistId: 'art016'}) CREATE (u)-[:FOLLOWS {since: date('2020-09-10')}]->(a);
MATCH (u:User {userId: 'usr012'}), (a:Artist {artistId: 'art006'}) CREATE (u)-[:FOLLOWS {since: date('2021-01-05')}]->(a);

MATCH (u:User {userId: 'usr013'}), (a:Artist {artistId: 'art001'}) CREATE (u)-[:FOLLOWS {since: date('2016-09-01')}]->(a);
MATCH (u:User {userId: 'usr013'}), (a:Artist {artistId: 'art003'}) CREATE (u)-[:FOLLOWS {since: date('2017-01-15')}]->(a);
MATCH (u:User {userId: 'usr013'}), (a:Artist {artistId: 'art006'}) CREATE (u)-[:FOLLOWS {since: date('2017-11-20')}]->(a);
MATCH (u:User {userId: 'usr013'}), (a:Artist {artistId: 'art008'}) CREATE (u)-[:FOLLOWS {since: date('2018-05-10')}]->(a);
MATCH (u:User {userId: 'usr013'}), (a:Artist {artistId: 'art018'}) CREATE (u)-[:FOLLOWS {since: date('2019-08-25')}]->(a);

MATCH (u:User {userId: 'usr014'}), (a:Artist {artistId: 'art006'}) CREATE (u)-[:FOLLOWS {since: date('2020-07-01')}]->(a);
MATCH (u:User {userId: 'usr014'}), (a:Artist {artistId: 'art007'}) CREATE (u)-[:FOLLOWS {since: date('2020-08-15')}]->(a);
MATCH (u:User {userId: 'usr014'}), (a:Artist {artistId: 'art017'}) CREATE (u)-[:FOLLOWS {since: date('2020-10-20')}]->(a);

MATCH (u:User {userId: 'usr015'}), (a:Artist {artistId: 'art001'}) CREATE (u)-[:FOLLOWS {since: date('2017-05-01')}]->(a);
MATCH (u:User {userId: 'usr015'}), (a:Artist {artistId: 'art005'}) CREATE (u)-[:FOLLOWS {since: date('2018-02-15')}]->(a);
MATCH (u:User {userId: 'usr015'}), (a:Artist {artistId: 'art018'}) CREATE (u)-[:FOLLOWS {since: date('2019-04-10')}]->(a);
MATCH (u:User {userId: 'usr015'}), (a:Artist {artistId: 'art019'}) CREATE (u)-[:FOLLOWS {since: date('2019-04-15')}]->(a);

// ----------------------------------------------------------------------------
// 14. RELACIONAMENTOS: USER -> FRIENDS_WITH -> User (amizade bidirecional)
// ----------------------------------------------------------------------------

MATCH (u1:User {userId: 'usr001'}), (u2:User {userId: 'usr003'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2019-05-10')}]->(u2);
MATCH (u1:User {userId: 'usr001'}), (u2:User {userId: 'usr009'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2020-01-15')}]->(u2);
MATCH (u1:User {userId: 'usr001'}), (u2:User {userId: 'usr015'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2020-08-20')}]->(u2);

MATCH (u1:User {userId: 'usr002'}), (u2:User {userId: 'usr006'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2020-03-05')}]->(u2);
MATCH (u1:User {userId: 'usr002'}), (u2:User {userId: 'usr008'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2020-07-12')}]->(u2);
MATCH (u1:User {userId: 'usr002'}), (u2:User {userId: 'usr014'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2021-02-28')}]->(u2);

MATCH (u1:User {userId: 'usr003'}), (u2:User {userId: 'usr009'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2018-11-01')}]->(u2);
MATCH (u1:User {userId: 'usr003'}), (u2:User {userId: 'usr013'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2019-03-20')}]->(u2);

MATCH (u1:User {userId: 'usr004'}), (u2:User {userId: 'usr007'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2021-04-15')}]->(u2);
MATCH (u1:User {userId: 'usr004'}), (u2:User {userId: 'usr010'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2021-09-01')}]->(u2);

MATCH (u1:User {userId: 'usr005'}), (u2:User {userId: 'usr013'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2018-02-14')}]->(u2);
MATCH (u1:User {userId: 'usr005'}), (u2:User {userId: 'usr015'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2019-06-30')}]->(u2);

MATCH (u1:User {userId: 'usr006'}), (u2:User {userId: 'usr012'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2020-10-05')}]->(u2);
MATCH (u1:User {userId: 'usr006'}), (u2:User {userId: 'usr014'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2021-05-18')}]->(u2);

MATCH (u1:User {userId: 'usr007'}), (u2:User {userId: 'usr011'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2019-12-25')}]->(u2);

MATCH (u1:User {userId: 'usr008'}), (u2:User {userId: 'usr012'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2021-03-10')}]->(u2);

MATCH (u1:User {userId: 'usr010'}), (u2:User {userId: 'usr015'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2022-01-15')}]->(u2);

MATCH (u1:User {userId: 'usr011'}), (u2:User {userId: 'usr013'}) CREATE (u1)-[:FRIENDS_WITH {since: date('2019-07-04')}]->(u2);

// ----------------------------------------------------------------------------
// 15. RELACIONAMENTOS: USER -> CREATED -> Playlist, Track -> IN_PLAYLIST -> Playlist
// ----------------------------------------------------------------------------

MATCH (u:User {userId: 'usr004'}), (p:Playlist {playlistId: 'pls001'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr009'}), (p:Playlist {playlistId: 'pls002'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr005'}), (p:Playlist {playlistId: 'pls003'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr003'}), (p:Playlist {playlistId: 'pls004'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr015'}), (p:Playlist {playlistId: 'pls005'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr007'}), (p:Playlist {playlistId: 'pls006'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr012'}), (p:Playlist {playlistId: 'pls007'}) CREATE (u)-[:CREATED]->(p);
MATCH (u:User {userId: 'usr001'}), (p:Playlist {playlistId: 'pls008'}) CREATE (u)-[:CREATED]->(p);

// Chill Vibes
MATCH (t:Track {trackId: 'trk028'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk026'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk034'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk037'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk015'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);
MATCH (t:Track {trackId: 'trk033'}), (p:Playlist {playlistId: 'pls001'}) CREATE (t)-[:IN_PLAYLIST {position: 6}]->(p);

// Workout Mix
MATCH (t:Track {trackId: 'trk022'}), (p:Playlist {playlistId: 'pls002'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk024'}), (p:Playlist {playlistId: 'pls002'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk007'}), (p:Playlist {playlistId: 'pls002'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk011'}), (p:Playlist {playlistId: 'pls002'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk044'}), (p:Playlist {playlistId: 'pls002'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);

// Late Night Jazz
MATCH (t:Track {trackId: 'trk025'}), (p:Playlist {playlistId: 'pls003'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk026'}), (p:Playlist {playlistId: 'pls003'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk027'}), (p:Playlist {playlistId: 'pls003'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk037'}), (p:Playlist {playlistId: 'pls003'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk038'}), (p:Playlist {playlistId: 'pls003'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);

// Rock Classico
MATCH (t:Track {trackId: 'trk001'}), (p:Playlist {playlistId: 'pls004'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk022'}), (p:Playlist {playlistId: 'pls004'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk023'}), (p:Playlist {playlistId: 'pls004'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk010'}), (p:Playlist {playlistId: 'pls004'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk012'}), (p:Playlist {playlistId: 'pls004'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);

// Brazilian Grooves
MATCH (t:Track {trackId: 'trk046'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk047'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk048'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk049'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk044'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);
MATCH (t:Track {trackId: 'trk045'}), (p:Playlist {playlistId: 'pls005'}) CREATE (t)-[:IN_PLAYLIST {position: 6}]->(p);

// Electronic Journey
MATCH (t:Track {trackId: 'trk004'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk005'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk006'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk050'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk051'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);
MATCH (t:Track {trackId: 'trk052'}), (p:Playlist {playlistId: 'pls006'}) CREATE (t)-[:IN_PLAYLIST {position: 6}]->(p);

// R&B Soul
MATCH (t:Track {trackId: 'trk034'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk035'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk036'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk042'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk016'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);
MATCH (t:Track {trackId: 'trk020'}), (p:Playlist {playlistId: 'pls007'}) CREATE (t)-[:IN_PLAYLIST {position: 6}]->(p);

// Indie Discoveries
MATCH (t:Track {trackId: 'trk013'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 1}]->(p);
MATCH (t:Track {trackId: 'trk014'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 2}]->(p);
MATCH (t:Track {trackId: 'trk015'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 3}]->(p);
MATCH (t:Track {trackId: 'trk031'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 4}]->(p);
MATCH (t:Track {trackId: 'trk033'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 5}]->(p);
MATCH (t:Track {trackId: 'trk003'}), (p:Playlist {playlistId: 'pls008'}) CREATE (t)-[:IN_PLAYLIST {position: 6}]->(p);

// ----------------------------------------------------------------------------
// 16. VERIFICACAO FINAL: Contagem de nos e arestas
// ----------------------------------------------------------------------------
// MATCH (n) RETURN labels(n)[0] AS tipo, count(n) AS total ORDER BY tipo;
// MATCH ()-[r]->() RETURN type(r) AS tipo, count(r) AS total ORDER BY tipo;
