#ifdef __MULLE_OBJC__
# import <MulleObjCTimeFoundation/MulleObjCTimeFoundation.h>
#else
# import <Foundation/Foundation.h>
#endif

//
// Regression test for:
//   +[NSDate dateWithTimeIntervalSinceNow:]  (was missing entirely)
//   -[NSDate isEqualToDate:]                 (was implemented but undeclared)
//
// Both are called here *without* a local forward declaration, so compiling
// this test with -Werror fails if the declarations are missing again.
//

int   main( void)
{
   @autoreleasepool
   {
      NSDate         *now;
      NSDate         *later;
      NSDate         *before;
      NSTimeInterval  delta;

      // +dateWithTimeIntervalSinceNow: must exist at runtime (Defect A)
      if( ! [NSDate respondsToSelector:@selector( dateWithTimeIntervalSinceNow:)])
      {
         printf( "FAIL: NSDate does not respond to dateWithTimeIntervalSinceNow:\n");
         return( 1);
      }
      printf( "+dateWithTimeIntervalSinceNow:: present\n");

      // one and a half seconds in the future
      now   = [NSDate date];
      later = [NSDate dateWithTimeIntervalSinceNow:1.5];
      if( ! later)
      {
         printf( "FAIL: dateWithTimeIntervalSinceNow:1.5 returned nil\n");
         return( 1);
      }

      delta = [later timeIntervalSinceDate:now];
      // allow some slack for the two "now" samples being taken at slightly
      // different times, but it must clearly be positive and near 1.5
      if( delta <= 1.0 || delta >= 2.0)
      {
         printf( "FAIL: dateWithTimeIntervalSinceNow:1.5 delta %.3f not near 1.5\n", delta);
         return( 1);
      }
      printf( "+dateWithTimeIntervalSinceNow:1.5: OK\n");

      // a negative interval goes into the past
      before = [NSDate dateWithTimeIntervalSinceNow:-10.0];
      delta  = [now timeIntervalSinceDate:before];
      if( delta <= 9.0 || delta >= 11.0)
      {
         printf( "FAIL: dateWithTimeIntervalSinceNow:-10 delta %.3f not near 10\n", delta);
         return( 1);
      }
      printf( "+dateWithTimeIntervalSinceNow:-10: OK\n");

      // -isEqualToDate: must be declared and usable (Defect B)
      if( ! [later isEqualToDate:later])
      {
         printf( "FAIL: isEqualToDate: self returned NO\n");
         return( 1);
      }
      if( [before isEqualToDate:later])
      {
         printf( "FAIL: isEqualToDate: different dates returned YES\n");
         return( 1);
      }
      if( [later isEqualToDate:nil])
      {
         printf( "FAIL: isEqualToDate: nil returned YES\n");
         return( 1);
      }
      printf( "-isEqualToDate:: OK\n");
   }

   return( 0);
}
