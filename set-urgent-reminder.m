// usage: set-urgent <reminder UUID or x-apple-reminder:// id> on|off|get
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <dlfcn.h>
#define S NSSelectorFromString
static id fetch(id st,id oid,NSError**e){return ((id(*)(id,SEL,id,NSError**))objc_msgSend)(st,S(@"fetchReminderWithObjectID:error:"),oid,e);}
static BOOL isU(id x){return ((BOOL(*)(id,SEL))objc_msgSend)(((id(*)(id,SEL))objc_msgSend)(x,S(@"urgentAlarmContext")),S(@"isUrgentStateEnabledForCurrentUser"));}
int main(int c,char**v){@autoreleasepool{
 if(c<2){fprintf(stderr,"usage: set-urgent <reminder id> [on|off|get]\n");return 2;}
 if(!dlopen("/System/Library/PrivateFrameworks/ReminderKit.framework/ReminderKit",RTLD_NOW)){fprintf(stderr,"ReminderKit not available\n");return 3;}
 NSUUID*u=[[NSUUID alloc]initWithUUIDString:[@(v[1]) lastPathComponent]];
 if(!u){fprintf(stderr,"bad reminder id\n");return 2;}
 NSString*m=c>2?@(v[2]):@"on"; NSError*e=nil;
 @try{
  id st=[NSClassFromString(@"REMStore") new];
  id oid=((id(*)(id,SEL,id))objc_msgSend)(NSClassFromString(@"REMReminder"),S(@"objectIDWithUUID:"),u);
  id r=fetch(st,oid,&e); if(!r){fprintf(stderr,"not found: %s\n",e.description.UTF8String);return 4;}
  if(![m isEqual:@"get"]){
   BOOL on=[m isEqual:@"on"];
   id sr=((id(*)(id,SEL,id))objc_msgSend)([NSClassFromString(@"REMSaveRequest") alloc],S(@"initWithStore:"),st);
   id ch=((id(*)(id,SEL,id))objc_msgSend)(sr,S(@"updateReminder:"),r);
   id cx=((id(*)(id,SEL))objc_msgSend)(ch,S(@"urgentAlarmContext"));
   ((void(*)(id,SEL,BOOL))objc_msgSend)(cx,S(@"setIsUrgentStateEnabledForCurrentUser:"),on);
   if(!((BOOL(*)(id,SEL,NSError**))objc_msgSend)(sr,S(@"saveSynchronouslyWithError:"),&e)){fprintf(stderr,"save failed: %s\n",e.description.UTF8String);return 5;}
   r=fetch([NSClassFromString(@"REMStore") new],oid,&e);
   if(!r||isU(r)!=on){fprintf(stderr,"saved but did not read back\n");return 6;}
  }
  printf("urgent=%d\n",isU(r));
 }@catch(NSException*x){fprintf(stderr,"ReminderKit changed: %s\n",x.description.UTF8String);return 7;}
}return 0;}
