/**
 * 功能：16位与32位的启动混合代码
 *
 *创建时间：2022年8月31日
 *作者：李述铜
 *联系邮箱: 527676163@qq.com
 *相关信息：此工程为《从0写x86 Linux操作系统》的前置课程，用于帮助预先建立对32位x86体系结构的理解。整体代码量不到200行（不算注释）
 *课程请见：https://study.163.com/course/introduction.htm?courseId=1212765805&_trace_c_p_k2_=0bdf1e7edda543a8b9a0ad73b5100990
 */
	#include "os.h"

	// 声明本地以下符号是全局的，在其它源文件中可以访问
	.global _start

	// 指定以下的代码生成16位的机器指令，这样才能在启动时的实模式下运行
  	.code16

	// 以下是代码区
 	.text

	// 起始地址: 位于0x7c00:
_start: 
	// cs代码段寄存器可以自动被设置为0
	// 初始化段寄存器
	// mov $0, %ds
	// x86不支持直接将立即数0赋值给段寄存器, 而是需要借助通用寄存器
	mov $0, %ax
	mov %ax, %ds
	mov %ax, %es
	mov %ax, %ss
	mov %ax, %gs
	mov %ax, %fs
	// 调试的时候可以查看Debug里Segs下的各个段寄存器的数值

	// %esp是x86架构中栈指针寄存器(Stack Pointer), 指向栈顶
	// NOTE: x86架构入栈是从高地址到低地址的
	mov $_start, %esp
	// 低地址 +----------------+
    //       |       ...       |
    //       |      栈区       |  <-- esp (初始指向_start，然后向低地址增长)
    //       +----------------+
    //       |      代码区     |  <-- _start (向高地址增长)
    //       |       ...       |
    //       +----------------+
	// 高地址

read_self_all:
	// 从磁盘读取更多的扇区到内存中
	mov $0x7e00, %bx	// 数据将被读取到的内存地址(偏移地址) or 写成下面这样:
	// mov $_start_32, %bx
	mov $0x2, %cx		// 设置要读取的扇区为2, 即从第2个扇区开始
	mov $0x240, %ax		// 高字节ah=0x02,表示读取磁盘扇区的功能号, 低字节al=0x40,表示要读取的扇区数量(64个扇区)
	mov $0x80, %dx		// 设置驱动号, 0x80通常表示第一个硬盘驱动器
	int $0x13			// 调用BIOS的磁盘服务中断
	jc read_self_all	// 检查进位标志(jump if carry), 如果进位标志被设置, 则跳回`read_self_all`重新尝试

	// 进入保护模式
	cli		// 关中断
	lgdt [gdt_desc]
	mov $1, %eax
	lmsw %ax
	jmp $KERNEL_CODE_SEG, $_start_32

	.org 0x1fe			// 十进制里的510
	.byte 0x55, 0xaa

	// 进入保护模式后需要使用32位指令
	.code32
	.text
_start_32:
	mov $KERNEL_DATA_SEG, %ax
	mov %ax, %ds
	mov %ax, %es
	mov %ax, %ss
	mov %ax, %gs
	mov %ax, %fs
	mov $_start, %esp
	jmp .

gdt_desc:
	.word (256*8)-1
	.long gdt_table
