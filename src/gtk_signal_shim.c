/**
 * gtk_signal_shim.c - Cavvy 函数指针 → GTK 裸 C 函数指针桥接
 *
 * Cavvy 的函数指针值是 16 字节闭包结构:
 *   offset 0: 裸函数地址
 *   offset 8: 环境/捕获指针(静态方法为 null)
 * 但 GTK 的 g_signal_connect_data 期望一个裸 C 函数指针(GCallback)。
 * 这个 shim 接收 Cavvy 闭包指针,解包出裸地址,再转发给 GTK。
 */

#include <gtk/gtk.h>

/* 从 Cavvy 闭包结构读取裸函数指针 */
static inline GCallback cavy_closure_to_callback(gpointer closure)
{
    if (closure == NULL) return NULL;
    /* 闭包布局: [0]=函数指针, [8]=环境指针 */
    return (GCallback)(*(gpointer *)closure);
}

/* 桥接 g_signal_connect_data,handler 参数接收 Cavvy 闭包 */
gulong cavy_signal_connect_data(gpointer instance,
                                const gchar *detailed_signal,
                                gpointer cavy_handler,
                                gpointer data,
                                GClosureNotify destroy_data,
                                GConnectFlags connect_flags)
{
    GCallback raw_handler = cavy_closure_to_callback(cavy_handler);
    return g_signal_connect_data(instance, detailed_signal, raw_handler,
                                 data, destroy_data, connect_flags);
}
