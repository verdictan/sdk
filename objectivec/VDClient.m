#import "VDClient.h"

@interface VDRedirectPolicy : NSObject <NSURLSessionTaskDelegate>
@end

@implementation VDRedirectPolicy
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task
    willPerformHTTPRedirection:(NSHTTPURLResponse *)response
    newRequest:(NSURLRequest *)request completionHandler:(void (^)(NSURLRequest *))completionHandler {
    completionHandler(nil);
}
@end

@implementation VDClient {
    NSString *_prefix;
    NSString *_authorization;
    NSURLSession *_session;
}

- (instancetype)initWithBase:(NSString *)base token:(NSString *)token {
    self = [super init];
    if (!self) return nil;
    NSURLComponents *url = [NSURLComponents componentsWithString:base];
    if (!url.host.length || ![@[@"https", @"http"] containsObject:url.scheme] ||
        url.query || url.fragment || url.user || url.password ||
        ![@[@"", @"/", @"/v1", @"/v1/"] containsObject:url.path] ||
        !token.length || [token rangeOfCharacterFromSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].location != NSNotFound)
        return nil;
    url.path = @"/v1/";
    _prefix = url.string;
    _authorization = [@"Bearer " stringByAppendingString:token];
    NSURLSessionConfiguration *config = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    config.HTTPShouldSetCookies = NO;
    config.URLCache = nil;
    config.timeoutIntervalForResource = 60;
    _session = [NSURLSession sessionWithConfiguration:config delegate:[VDRedirectPolicy new] delegateQueue:nil];
    return self;
}

- (void)dealloc {
    [_session finishTasksAndInvalidate];
}

- (void)request:(NSString *)method path:(NSString *)path body:(NSString *)body
     completion:(VDCompletion)completion {
    NSURL *url = [NSURL URLWithString:[_prefix stringByAppendingString:path]];
    if (![url.standardizedURL.absoluteString hasPrefix:_prefix]) {
        completion(0, @"", [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorBadURL userInfo:nil]);
        return;
    }
    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:url];
    req.HTTPMethod = method;
    [req setValue:_authorization forHTTPHeaderField:@"Authorization"];
    [req setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    if (body) {
        req.HTTPBody = [body dataUsingEncoding:NSUTF8StringEncoding];
        [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    }
    [[_session dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *res, NSError *error) {
        NSString *text = data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : nil;
        completion([(NSHTTPURLResponse *)res statusCode], text ?: @"", error);
    }] resume];
}

- (void)agents:(VDCompletion)completion {
    [self request:@"GET" path:@"agents" body:nil completion:completion];
}

- (void)gateways:(VDCompletion)completion {
    [self request:@"GET" path:@"gateways" body:nil completion:completion];
}

- (void)teams:(VDCompletion)completion {
    [self request:@"GET" path:@"teams" body:nil completion:completion];
}

- (void)policies:(VDCompletion)completion {
    [self request:@"GET" path:@"policies" body:nil completion:completion];
}

- (void)models:(VDCompletion)completion {
    [self request:@"GET" path:@"models" body:nil completion:completion];
}

- (void)chat:(NSString *)body completion:(VDCompletion)completion {
    [self request:@"POST" path:@"chat/completions" body:body completion:completion];
}

- (void)responses:(NSString *)body completion:(VDCompletion)completion {
    [self request:@"POST" path:@"responses" body:body completion:completion];
}
@end
