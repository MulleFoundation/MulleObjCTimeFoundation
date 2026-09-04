//
//  main.m
//  archiver-test
//
//  Created by Nat! on 19.04.16.
//  Copyright © 2016 Mulle kybernetiK. All rights reserved.
//

#ifdef __MULLE_OBJC__
# import <MulleObjCTimeFoundation/MulleObjCTimeFoundation.h>
# import <MulleObjCValueFoundation/MulleObjCValueFoundation.h>
#else
# import <Foundation/Foundation.h>
# pragma message( "Apple Foundation")
#endif


static struct
{
   NSInteger          *sequence;
   NSInteger          storage[ 3];
   NSUInteger         i_storage;
   NSConditionLock    *lock;
} Self;



@interface Foo : NSObject
@end


@implementation Foo

+ (void) run:(NSNumber *) nr
{
   NSInteger   i;

   i = [nr unsignedIntegerValue];
   for(;;)
   {
      [Self.lock lockWhenCondition:i];

      if( i != *Self.sequence)
         abort();

      Self.i_storage = (Self.i_storage + 1) % 3;
      Self.sequence  = &Self.storage[ Self.i_storage];
      *Self.sequence = ++i;

      [Self.lock unlockWithCondition:i];
      ++i;
      if( i >= 10)
         break;
   }
}

@end


int   main( int argc, const char * argv[])
{
   NSThread   *thread;

   Self.sequence = &Self.storage[ 0];
   Self.lock     = [[[NSConditionLock alloc] initWithCondition:0] autorelease];

   // Use a joinable thread instead of detachNewThreadSelector: so we can
   // mulleJoin it below. A detached thread's TLS may not be reclaimed before
   // the process exits, which valgrind reports as a (false-positive) leak.
   thread = [[[NSThread alloc] initWithTarget:[Foo class]
                                     selector:@selector( run:)
                                       object:@(0)] autorelease];
   [thread mulleStart];

   [[Foo class] run:@(1)];

   [thread mulleJoin];

   return( 0);
}
