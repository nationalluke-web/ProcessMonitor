//
//  utilities.m
//  ProcessMonitor
//
//  Created by Patrick Wardle on 9/1/19.
//  Copyright © 2020 Objective-See. All rights reserved.
//

#import "utilities.h"

//convert es_string_token_t to string
NSString* convertStringToken(es_string_token_t* stringToken)
{
    //string
    NSString* string = nil;
    
    //sanity check(s)
    if( (NULL == stringToken) ||
        (NULL == stringToken->data) ||
        (stringToken->length <= 0) )
    {
        //bail
        goto bail;
    }
        
    //convert to data, then to string
    string = [[NSString alloc] initWithBytes:stringToken->data length:stringToken->length encoding:NSUTF8StringEncoding];
    
bail:
    
    return string;
}

// parses environment string |env| and writes the key to |key| and the value to |value|
void convertEnvironmentVariableStringToKeyValue(NSString *env, NSString **key, NSString **value)
{
    NSRange firstEquals = [env rangeOfString:@"="];
    if(firstEquals.length == NSNotFound)
    {
        return;
    }
    
    @try
    {
        NSString *keySubStr = [env substringToIndex:firstEquals.location];
        if(keySubStr != nil && keySubStr.length > 0)
        {
            *key = keySubStr;
        }
        else
        {
            // key cannot be empty, fail fast
            return;
        }
        
        NSString *valueSubStr = [env substringFromIndex:firstEquals.location + 1];
        // either empty or contains value, either is fine
        *value = valueSubStr;
    }
    // should never happen but just in case
    @catch (NSException *exception)
    {
        return;
    }
}

//escape a string for safe embedding as a JSON string value
// handles quotes, backslashes, and control characters (e.g. from process names/paths/args)
NSString* escapeJSONString(NSString* string)
{
    //sanity check
    if(nil == string)
    {
        return @"";
    }

    //escaped string
    NSMutableString* escaped = [NSMutableString stringWithCapacity:string.length];

    //process each (utf-16) character
    for(NSUInteger i = 0; i < string.length; i++)
    {
        //current character
        unichar character = [string characterAtIndex:i];

        switch(character)
        {
            //backslash
            case '\\':
                [escaped appendString:@"\\\\"];
                break;

            //double quote
            case '"':
                [escaped appendString:@"\\\""];
                break;

            //newline
            case '\n':
                [escaped appendString:@"\\n"];
                break;

            //carriage return
            case '\r':
                [escaped appendString:@"\\r"];
                break;

            //tab
            case '\t':
                [escaped appendString:@"\\t"];
                break;

            default:

                //remaining control characters
                // escape as \u00XX
                if(character < 0x20)
                {
                    [escaped appendFormat:@"\\u%04x", character];
                }
                //everything else
                // append as-is
                else
                {
                    [escaped appendFormat:@"%C", character];
                }

                break;
        }
    }

    return escaped;
}
