-- 1. List all songs in a specific album, ordered by track number
SELECT song.title
FROM song 
JOIN album ON song.album_id = album.album_id
WHERE album.title = 'Album Title Here'
ORDER BY song.track_number;

-- 2. Find all playlists owned by a specific user
SELECT playlist.title
FROM playlist
JOIN users ON playlist.user_id = users.user_id
WHERE users.username = '[Username Here]';

-- 3. Show all users who are following a given artist
SELECT users.username
FROM users
JOIN user_follows_artist ON users.user_id = user_follows_artist.user_id
JOIN artist ON user_follows_artist.artist_id = artist.artist_id
WHERE artist.artist_name = '[Artist Name]';

-- 4. Retrieve all streaming events for a specific user in the past 30 days
SELECT *
FROM streaming_event
JOIN users ON streaming_event.user_id = users.user_id
WHERE users.username = '[Username Here]'
AND streaming_event.stream_timestamp >= CURRENT_DATE - INTERVAL 30 DAY;
   
-- 5. List all songs that have been marked explicit
SELECT title
FROM song
WHERE explicit_content_flag = TRUE;

-- 6. Find the top 10 most-played songs of all time (by total stream count)
SELECT song.title, COUNT(*) AS total_streams
FROM streaming_event
JOIN song ON streaming_event.song_id = song.song_id
GROUP BY song.song_id, song.title
ORDER BY total_streams DESC
LIMIT 10;

-- 7. List every artist and the total number of streams across all their songs
SELECT artist.artist_name, COUNT(streaming_event.stream_id) AS total_streams
FROM artist
LEFT JOIN album ON artist.artist_id = album.primary_artist_id
LEFT JOIN song on album.album_id = song.album_id
LEFT JOIN streaming_event ON song.song_id = streaming_event.song_id
GROUP BY artist.artist_id,, artist.artist_name
ORDER BY total_streams DESC;

-- 8. For each user, show how many unique songs they have listened to
SELECT users.username, COUNT(DISTINCT streaming_event.song_id) AS unique_songs_listened
FROM users
JOIN streaming_event ON users.user_id = streaming_event.user_id
GROUP BY users.user_id, users.username;

-- 9. Find all songs that appear in more than one playlist
SELECT song.title
FROM playlist_song
JOIN song ON playlist_song.song_id = song.song_id
GROUP BY song.song_id, song.title
HAVING COUNT(DISTINCT playlist_song.playlist_id) > 1;

-- 10. List users who have never streamed a song (no listening history)
SELECT users.username
FROM users
LEFT JOIN streaming_event ON users.user_id = streaming_event.user_id
WHERE streaming_event.stream_id IS NULL;

-- 11. For each user, find their single most-listened-to artist (by stream count)
-- user_artist = stream count for every (user, artist) pair; keep the pair(s) matching that user's highest count
-- A tie returns every tied artist
SELECT user_artist.username, user_artist.artist_name
FROM (
    SELECT users.user_id, users.username, artist.artist_id, artist.artist_name, COUNT(*) AS stream_count
    FROM users
    JOIN streaming_event ON users.user_id = streaming_event.user_id
    JOIN song ON streaming_event.song_id = song.song_id
    JOIN album ON song.album_id = album.album_id
    JOIN artist ON album.primary_artist_id = artist.artist_id
    GROUP BY users.user_id, users.username, artist.artist_id, artist.artist_name
) AS user_artist
WHERE user_artist.stream_count = (
    SELECT MAX(counts.stream_count)
    FROM (
        SELECT streaming_event.user_id, COUNT(*) AS stream_count
        FROM streaming_event
        JOIN song ON streaming_event.song_id = song.song_id
        JOIN album ON song.album_id = album.album_id
        GROUP BY streaming_event.user_id, album.primary_artist_id
    ) AS counts
    WHERE counts.user_id = user_artist.user_id
)
ORDER BY user_artist.username;

-- 12. List all pairs of users who mutually follow each other
SELECT f1.follower_user_id AS user1_id, f1.following_user_id AS user2_id
FROM user_follows_user AS f1
JOIN user_follows_user AS f2 
ON f1.follower_user_id = f2.following_user_id 
AND f1.following_user_id = f2.follower_user_id;

-- 13. Find albums where every song has been streamed at least once
SELECT album.title
FROM album
JOIN song ON album.album_id = song.album_id
LEFT JOIN streaming_event ON song.song_id = streaming_event.song_id
GROUP BY album.album_id, album.title
HAVING COUNT(DISTINCT song.song_id) = COUNT(DISTINCT streaming_event.song_id);

-- 14. Calculate the average song duration per genre, ordered by average duration descending
SELECT genre.genre_name, AVG(song.duration_seconds) AS average_duration
FROM song
JOIN song_genre ON song.song_id = song_genre.song_id
JOIN genre ON song_genre.genre_id = genre.genre_id
GROUP BY genre.genre_id, genre.genre_name
ORDER BY average_duration DESC;

