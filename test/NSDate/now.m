//
//  now.m
//  MulleObjCTimeFoundation
//
//  Copyright (c) 2026 Nat! - Mulle kybernetiK. All rights reserved.
//
//  +timeIntervalSince1970 is the class-level counterpart of the instance
//  method: reading "now" must not require an ephemeral NSDate. The actual
//  value is not printed (it is wall clock); only the invariants are.
//

#import <MulleObjCTimeFoundation/MulleObjCTimeFoundation.h>

#include <math.h>


int   main( void)
{
   NSTimeInterval   since1970;
   NSTimeInterval   since2001;
   NSTimeInterval   delta;
   NSDate          *date;

   since1970 = [NSDate timeIntervalSince1970];
   since2001 = [NSDate timeIntervalSinceReferenceDate];

   // the two class methods read the same clock, so their difference is the
   // 1970/2001 offset (up to the moment between the two calls)
   delta = since1970 - since2001;
   mulle_printf( "offset from reference date: %s\n",
                 fabs( delta - NSTimeIntervalSince1970) < 1.0 ? "YES" : "NO");

   // and it agrees with the instance method
   date = [NSDate date];
   mulle_printf( "instance agrees: %s\n",
                 fabs( [date timeIntervalSince1970] - since1970) < 5.0 ? "YES" : "NO");

   return( 0);
}