//
//  SweetBakeWidgetBridge.m
//  sweetbakeapp
//

#import <React/RCTBridgeModule.h>

@interface RCT_EXTERN_MODULE(SweetBakeWidgetBridge, NSObject)

RCT_EXTERN_METHOD(saveWidgetData:(NSString *)upcomingOrderJson
                  neededAddonsJson:(NSString *)neededAddonsJson
                  dailyOverviewJson:(NSString *)dailyOverviewJson)

RCT_EXTERN_METHOD(consumePendingActions:(RCTPromiseResolveBlock)resolve
                  rejecter:(RCTPromiseRejectBlock)reject)

@end
