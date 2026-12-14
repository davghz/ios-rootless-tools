/* Minimal libproc.h for the iOS SDK.
 *
 * The iOS SDK exports proc_pidinfo(2) and proc_pidpath(2) from libSystem but
 * does not ship <libproc.h> or <sys/proc_info.h>. Struct layouts are copied
 * from the macOS SDK's <sys/proc_info.h> so the kernel and the caller agree.
 */
#ifndef _IOS_LIBPROC_H_
#define _IOS_LIBPROC_H_

#include <sys/types.h>
#include <sys/param.h>
#include <sys/mount.h>

struct vinfo_stat {
	uint32_t	vst_dev;
	uint16_t	vst_mode;
	uint16_t	vst_nlink;
	uint64_t	vst_ino;
	uid_t		vst_uid;
	gid_t		vst_gid;
	int64_t		vst_atime;
	int64_t		vst_atimensec;
	int64_t		vst_mtime;
	int64_t		vst_mtimensec;
	int64_t		vst_ctime;
	int64_t		vst_ctimensec;
	int64_t		vst_birthtime;
	int64_t		vst_birthtimensec;
	off_t		vst_size;
	int64_t		vst_blocks;
	int32_t		vst_blksize;
	uint32_t	vst_flags;
	uint32_t	vst_gen;
	uint32_t	vst_rdev;
	int64_t		vst_qspare[2];
};

struct vnode_info {
	struct vinfo_stat	vi_stat;
	int			vi_type;
	int			vi_pad;
	fsid_t			vi_fsid;
};

struct vnode_info_path {
	struct vnode_info	vip_vi;
	char			vip_path[MAXPATHLEN];
};

struct proc_vnodepathinfo {
	struct vnode_info_path	pvi_cdir;
	struct vnode_info_path	pvi_rdir;
};

struct proc_taskinfo {
	uint64_t	pti_virtual_size;
	uint64_t	pti_resident_size;
	uint64_t	pti_total_user;
	uint64_t	pti_total_system;
	uint64_t	pti_threads_user;
	uint64_t	pti_threads_system;
	int32_t		pti_policy;
	int32_t		pti_faults;
	int32_t		pti_pageins;
	int32_t		pti_cow_faults;
	int32_t		pti_messages_sent;
	int32_t		pti_messages_received;
	int32_t		pti_syscalls_mach;
	int32_t		pti_syscalls_unix;
	int32_t		pti_csw;
	int32_t		pti_threadnum;
	int32_t		pti_numrunning;
	int32_t		pti_priority;
};

#define PROC_PIDTASKINFO		4
#define PROC_PIDVNODEPATHINFO		9
#define PROC_PIDPATHINFO_MAXSIZE	(4 * MAXPATHLEN)

#define PROC_PIDTASKINFO_SIZE		(sizeof(struct proc_taskinfo))
#define PROC_PIDVNODEPATHINFO_SIZE	(sizeof(struct proc_vnodepathinfo))

int proc_pidinfo(int, int, uint64_t, void *, int);
int proc_pidpath(int, void *, uint32_t);

#endif
