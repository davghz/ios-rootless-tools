/* Minimal net/route.h for the iOS SDK.
 *
 * iOS ships <net/if.h> (with struct if_msghdr/if_msghdr2) and <net/if_var.h>
 * but not <net/route.h>. htop only needs the NET_RT_IFLIST2 sysctl flavour
 * and RTM_IFINFO2, so provide just those.
 */
#ifndef _IOS_NET_ROUTE_H_
#define _IOS_NET_ROUTE_H_

#include <sys/socket.h>
#include <net/if.h>

#define NET_RT_IFLIST2	6
#define RTM_IFINFO2	0x12

#endif
