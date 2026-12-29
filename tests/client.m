#import "../objectivec/VDClient.h"

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        VDClient *api = [[VDClient alloc] initWithBase:@(argv[1]) token:@"control"];
        VDClient *gateway = [[VDClient alloc] initWithBase:@(argv[2]) token:@"application"];
        if (!api || !gateway) return 1;
        dispatch_semaphore_t done = dispatch_semaphore_create(0);
        VDCompletion show = ^(NSInteger status, NSString *body, NSError *error) {
            if (error) exit(1);
            printf("%ld %s\n", (long)status, body.UTF8String);
            dispatch_semaphore_signal(done);
        };
        [api agents:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [api gateways:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [api teams:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [api policies:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [gateway models:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [gateway chat:@(argv[3]) completion:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [gateway responses:@(argv[3]) completion:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
        [api request:@"GET" path:@"agents?limit=1" body:nil completion:show];
        dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    }
    return 0;
}
