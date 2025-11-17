// server.js
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');

// إنشاء تطبيق Express
const app = express();
const server = http.createServer(app);

// إعداد Socket.IO مع السماح بالـ CORS
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// عداد اللايكات
let likes = 0;

// عند اتصال عميل جديد
io.on('connection', (socket) => {
  console.log('✅ A user connected:', socket.id);

  // إرسال اللايكات الحالية للعميل الجديد
  socket.emit('like_update', likes);

  // إرسال رسالة انضمام مشاهد جديد للعميل الجديد
  socket.emit('viewer_joined', 'A new viewer joined');

  // استقبال لايك من العميل
  socket.on('like', () => {
    likes++;
    console.log('❤️ Likes:', likes);
    io.emit('like_update', likes); // تحديث كل العملاء
  });

  // استقبال حالة التشغيل من العميل
  socket.on('playback', (data) => {
    console.log('▶️ Playback status from', socket.id, data);
  });

  // عند فصل العميل
  socket.on('disconnect', () => {
    console.log('❌ A user disconnected:', socket.id);
  });
});

// بدء السيرفر على البورت 3000
server.listen(3000, () => {
  console.log('🌐 Socket server listening on http://localhost:3000');
});
