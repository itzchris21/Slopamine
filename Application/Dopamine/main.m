//
//  main.m
//  Dopamine
//
//  Created by Lars Fröder on 23.09.23.
//

#import <UIKit/UIKit.h>
#import "DOAppDelegate.h"

#import "DOEnvironmentManager.h"
#import <libjailbreak/info.h>
#import <libjailbreak/jbclient_xpc.h>
#import "DOExploitManager.h"
#import <sys/utsname.h>
#import <sys/sysctl.h>

static void runLabDryLog(void) {
	struct utsname systemInfo = {0};
	char build[64] = {0};
	size_t buildSize = sizeof(build);
	if (uname(&systemInfo) != 0) strcpy(systemInfo.machine, "unknown");
	if (sysctlbyname("kern.osversion", build, &buildSize, NULL, 0) != 0)
		strcpy(build, "unknown");

	DOExploitManager *manager = [DOExploitManager sharedManager];
	printf("DRY_LOG device=%s build=%s os=%s\n", systemInfo.machine,
		build, DOEnvironmentManager.sharedManager.systemVersion.UTF8String);
	for (ExploitType type = 0; type < EXPLOIT_TYPE_COUNT; type++) {
		NSArray<DOExploit *> *available = [[manager availableExploitsForType:type]
			allObjects];
		NSArray<NSString *> *names = [available valueForKey:@"displayName"];
		DOExploit *selected = nil;
		switch (type) {
			case EXPLOIT_TYPE_KERNEL: selected = manager.selectedKernelExploit; break;
			case EXPLOIT_TYPE_PAC: selected = manager.selectedPACBypass; break;
			case EXPLOIT_TYPE_PPL: selected = manager.selectedPPLBypass; break;
			default: break;
		}
		printf("DRY_LOG type=%u available=%s selected=%s\n", type,
			names.description.UTF8String,
			selected.displayName.UTF8String ?: "none");
	}
	printf("DRY_LOG result=complete exploit_init=skipped jailbreak=skipped\n");
}

int main(int argc, char * argv[]) {
	for (int i = 1; i < argc; i++) {
		if (!strcmp(argv[i], "--lab-dry-log")) {
			@autoreleasepool { runLabDryLog(); }
			return 0;
		}
	}

    if (argc >= 3) {
        if (!strcmp(argv[1], "trollstore")) {
            if (!strcmp(argv[2], "delete-bootstrap")) {
                [[DOEnvironmentManager sharedManager] deleteBootstrap];
            }
            else if (!strcmp(argv[2], "hide-jailbreak")) {
                [[DOEnvironmentManager sharedManager] setJailbreakHidden:YES];
            }
            return 0;
        }
    }
    
    if (argc >= 2) {
        // Legacy, called by Dopamine 1.x before initiating a jbupdate
        // As updating from 1.x to 2.x is unsupported, just initiate a device reboot
        if (!strcmp(argv[1], "prepare_jbupdate")) {
            [[DOEnvironmentManager sharedManager] reboot];
            return 0;
        }
    }
    
    if ([DOEnvironmentManager sharedManager].isJailbroken) {
        setenv("PATH", "/sbin:/bin:/usr/sbin:/usr/bin:/var/jb/sbin:/var/jb/bin:/var/jb/usr/sbin:/var/jb/usr/bin", 1);
        setenv("TERM", "xterm-256color", 1);
    }
    
    NSString * appDelegateClassName;
    @autoreleasepool {
        // Setup code that might create autoreleased objects goes here.
        appDelegateClassName = NSStringFromClass([DOAppDelegate class]);
    }
    return UIApplicationMain(argc, argv, nil, appDelegateClassName);
}
