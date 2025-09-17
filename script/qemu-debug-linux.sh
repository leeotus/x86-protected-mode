#! /bin/bash

# 适用于Linux
export DISPLAY=localhost:10.0
# qemu-system-i386 -daemonize -m 512M -s -S -drive file=disk.img,index=0,media=disk,format=raw -display sdl, gl=on
qemu-system-i386 -daemonize -m 512M -s -S -drive file=disk.img,index=0,media=disk,format=raw -display sdl,gl=on -vga std -monitor tcp:127.0.0.1:4444,server,nowait
# * 通过另外开启一个terminal， 使用命令： `nc 127.0.0.1 4444`可以启动qemu的monitor来查看qemu模拟器的信息