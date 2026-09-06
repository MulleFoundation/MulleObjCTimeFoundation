### 0.2.6



* NSDate initWithTimeIntervalSinceReferenceDate: now releases the intermediate instance it previously abandoned
* stress tests use joinable threads (mulleStart/mulleJoin) instead of detachNewThreadSelector:, making shutdown deterministic and valgrind-clean
