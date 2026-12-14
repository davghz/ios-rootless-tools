/* Minimal libproc.h for the iOS SDK.
 *
 * The iOS SDK exports proc_pidinfo(2) from libSystem but does not ship
 * <libproc.h> or <sys/proc_info.h>. This header provides just the process
 * info flavours used by tmux (osdep-darwin.c), with struct layouts copied
 * from the macOS SDK's <sys/proc_info.h> so the kernel and the caller agree
 * on sizes and offsets.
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

struct proc_fdinfo {
	int32_t			proc_fd;
	uint32_t		proc_fdtype;
};

#define PROC_PIDLISTFDS			1
#define PROC_PIDLISTFD_SIZE		(sizeof(struct proc_fdinfo))

struct proc_bsdshortinfo {
	uint32_t	pbsi_pid;
	uint32_t	pbsi_ppid;
	uint32_t	pbsi_pgid;
	uint32_t	pbsi_status;
	char		pbsi_comm[MAXCOMLEN];
	uint32_t	pbsi_flags;
	uid_t		pbsi_uid;
	gid_t		pbsi_gid;
	uid_t		pbsi_ruid;
	gid_t		pbsi_rgid;
	uid_t		pbsi_svuid;
	gid_t		pbsi_svgid;
	uint32_t	pbsi_rfu;
};

#define PROC_PIDVNODEPATHINFO		9
#define PROC_PIDT_SHORTBSDINFO		13

int proc_pidinfo(int, int, uint64_t, void *, int);

#endif
