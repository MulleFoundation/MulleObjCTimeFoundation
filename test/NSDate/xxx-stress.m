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


// This test has a recorded xxx-stress.stdout with deterministic output
// (the condition lock forces strict lockstep ordering). We therefore cannot
// reduce the iteration/thread count under valgrind without breaking the
// output comparison. The main valgrind cost here is thread creation, which we
// keep bounded by joining the threads (see main). The loop count is CPU-bound
// but tolerable.
#define N_THREADS   16
#define LOOPS       1000

static int   forever;
static int   quiet;


@implementation NSConditionLock( Test)

- (void) runThread:(NSNumber *) argument
{
   NSInteger    value;
   int          i;
   int          threadno;

   threadno = [argument intValue];
   value    = (NSInteger) threadno;
   for( i = 0; i < LOOPS; i++)
   {
      [self lockWhenCondition:value];
      if( ! quiet)
         mulle_printf( "%d #%d: %ld\n",
                  threadno,
                  i,
                  (long) [self condition]);
      [self unlockWithCondition:value + 1];
      value += N_THREADS;
   }
}


@end



int   main( int argc, const char * argv[])
{
   NSConditionLock   *lock;
   int               i;

#ifdef __MULLE_OBJC__
   if( mulle_objc_global_check_universe( __MULLE_OBJC_UNIVERSENAME__) != mulle_objc_universe_is_ok)
      return( 1);
#endif

   forever  = argc == 2;
   quiet    = forever;

   lock = [[NSConditionLock alloc] initWithCondition:0];
   do
   {
      NSThread   *thread;

      if( ! quiet)
         mulle_printf( "0. %ld\n", [lock condition]);

      // Use joinable threads (mulleStart) instead of detachNewThreadSelector:
      // so we can mulleJoin them below. A detached thread's TLS may not be
      // reclaimed before the process exits, which valgrind reports as a
      // (false-positive) leak.
      mulle_alloca_do( threads, NSThread *, N_THREADS)
      {
         for( i = 1; i <= N_THREADS; i++)
         {
            thread = [[[NSThread alloc] initWithTarget:lock
                                              selector:@selector( runThread:)
                                                object:[NSNumber numberWithInt:i]] autorelease];
            threads[ i - 1] = thread;
            [thread mulleStart];
         }

         // all threads should be running now, lets go
         [lock lockWhenCondition:0];
         [lock unlockWithCondition:1];

         [lock lockWhenCondition:N_THREADS*LOOPS+1];
         [lock unlockWithCondition:0];

         for( i = 0; i < N_THREADS; i++)
            [threads[ i] mulleJoin];
      }

      if( forever)
         mulle_fprintf( stderr, ".");
   }
   while( forever);

   [lock release];

   return( 0);
}
