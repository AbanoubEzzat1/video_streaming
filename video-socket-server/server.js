const io = require('socket.io')(3000, {
  cors: { origin: "*" }
});

let likes = 0;

io.on('connection', socket => {
  console.log('A user connected');

  socket.emit('like_update', likes);

  socket.on('like', () => {
    likes++;
    io.emit('like_update', likes); 
  });

  socket.on('playback', data => {
    console.log('Playback status:', data.status);
  });

  socket.broadcast.emit('viewer_joined', 'A new viewer');

  socket.on('disconnect', () => {
    console.log('A user disconnected');
  });
});
