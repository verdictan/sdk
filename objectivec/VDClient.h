#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^VDCompletion)(NSInteger status, NSString *body, NSError * _Nullable error);

@interface VDClient : NSObject
- (instancetype)init NS_UNAVAILABLE;
- (nullable instancetype)initWithBase:(NSString *)base token:(NSString *)token;
- (void)request:(NSString *)method path:(NSString *)path body:(nullable NSString *)body
     completion:(VDCompletion)completion;
- (void)agents:(VDCompletion)completion;
- (void)gateways:(VDCompletion)completion;
- (void)teams:(VDCompletion)completion;
- (void)policies:(VDCompletion)completion;
- (void)models:(VDCompletion)completion;
- (void)chat:(NSString *)body completion:(VDCompletion)completion;
- (void)responses:(NSString *)body completion:(VDCompletion)completion;
@end

NS_ASSUME_NONNULL_END
