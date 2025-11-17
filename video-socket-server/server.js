const io = require('socket.io')(3000, {
  cors: { origin: "*" }
});

let likes = 0;

io.on('connection', socket => {
  console.log('A user connected');

  // إرسال اللايكات الحالية عند الانضمام
  socket.emit('like_update', likes);

  // استقبال لايك من العميل
  socket.on('like', () => {
    likes++;
    io.emit('like_update', likes); // تحديث كل العملاء
  });

  // استقبال حالة التشغيل
  socket.on('playback', data => {
    console.log('Playback status:', data.status);
  });

  // انضمام مشاهد جديد
  socket.broadcast.emit('viewer_joined', 'A new viewer');

  socket.on('disconnect', () => {
    console.log('A user disconnected');
  });
});
