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


// The condition lock forces strict lockstep ordering, so each thread can
// check that the condition it observed after acquiring the lock is the one
// it waited for. No output is produced, the value of the check is the test.
// The main valgrind cost here is thread creation, which we keep bounded by
// joining the threads (see main). The loop count is CPU-bound but tolerable.
#define N_THREADS   16
#define LOOPS       1000

static int   forever;
static int   n_failed;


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
      // the condition lock guarantees strict lockstep ordering, so
      // after acquiring, the condition must be the one we waited for
      if( [self condition] != value)
      {
         n_failed++;
         mulle_fprintf( stderr, "%d #%d: condition %ld != %ld\n",
                        threadno,
                        i,
                        (long) [self condition],
                        (long) value);
      }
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

   lock = [[NSConditionLock alloc] initWithCondition:0];
   do
   {
      NSThread   *thread;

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

   return( n_failed ? 1 : 0);
}
