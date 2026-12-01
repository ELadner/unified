#include "inc_array"
#include "nwnx_tests"

// Tests for the json-backed inc_array. The type-mismatch and out-of-range checks log ERROR / WARNING lines on purpose.

void main()
{
    WriteTimestampedLogEntry("inc_array unit test begin..");

    object oMod  = GetModule();
    object oArea = GetFirstArea();
    string s;

    // --- empty ------------------------------------------------------------------------------------
    Array_Clear("jt_int");
    NWNX_Tests_Report("inc_array", "new array is empty", Array_Size("jt_int") == 0);
    NWNX_Tests_Report("inc_array", "stored as a plain json array", JsonGetType(GetLocalJson(oMod, "json_array_jt_int")) == JSON_TYPE_ARRAY);
    NWNX_Tests_Report("inc_array", "find in empty array", Array_Find_Int("jt_int", 1) == INVALID_INDEX);
    NWNX_Tests_Report("inc_array", "contains in empty array", !Array_Contains_Str("jt_int", "x"));
    NWNX_Tests_Report("inc_array", "at out of range", Array_At_Int("jt_int", 0) == 0);

    // --- ints: push, at, find, contains ------------------------------------------------------
    Array_PushBack_Int("jt_int", 30);
    Array_PushBack_Int("jt_int", 10);
    Array_PushBack_Int("jt_int", 20);
    NWNX_Tests_Report("inc_array", "int size", Array_Size("jt_int") == 3);
    NWNX_Tests_Report("inc_array", "int at 1", Array_At_Int("jt_int", 1) == 10);
    NWNX_Tests_Report("inc_array", "ints stored as json ints", JsonDump(GetLocalJson(oMod, "json_array_jt_int")) == "[30,10,20]");
    NWNX_Tests_Report("inc_array", "find at index 0", Array_Find_Int("jt_int", 30) == 0);
    NWNX_Tests_Report("inc_array", "find at index 2", Array_Find_Int("jt_int", 20) == 2);
    NWNX_Tests_Report("inc_array", "find missing", Array_Find_Int("jt_int", 99) == INVALID_INDEX);
    NWNX_Tests_Report("inc_array", "contains int", Array_Contains_Int("jt_int", 10));
    NWNX_Tests_Report("inc_array", "not contains int", !Array_Contains_Int("jt_int", 11));

    // --- element type checks ------------------------------------------------------------------
    NWNX_Tests_Report("inc_array", "at_str on an int element", Array_At_Str("jt_int", 0) == "");
    NWNX_Tests_Report("inc_array", "at_flt on an int element", Array_At_Flt("jt_int", 0) == 0.0);
    NWNX_Tests_Report("inc_array", "at_obj on an int element", Array_At_Obj("jt_int", 0) == OBJECT_INVALID);
    NWNX_Tests_Report("inc_array", "find_str doesn't match an int", Array_Find_Str("jt_int", "30") == INVALID_INDEX);
    NWNX_Tests_Report("inc_array", "contains_flt doesn't match an int", !Array_Contains_Flt("jt_int", 30.0));
    Array_Clear("jt_mix");
    Array_PushBack_Flt("jt_mix", 4.0);
    Array_PushBack_Int("jt_mix", 4);
    Array_PushBack_Str("jt_mix", "4");
    NWNX_Tests_Report("inc_array", "mixed elements keep their json types", JsonDump(GetLocalJson(oMod, "json_array_jt_mix")) == "[4.0,4,\"4\"]");
    NWNX_Tests_Report("inc_array", "find_int skips an equal float", Array_Find_Int("jt_mix", 4) == 1);
    NWNX_Tests_Report("inc_array", "find_flt finds the float", Array_Find_Flt("jt_mix", 4.0) == 0);
    NWNX_Tests_Report("inc_array", "find_str finds the string", Array_Find_Str("jt_mix", "4") == 2);
    NWNX_Tests_Report("inc_array", "at_flt on 4.0", Array_At_Flt("jt_mix", 0) == 4.0);
    NWNX_Tests_Report("inc_array", "at_int on a float element", Array_At_Int("jt_mix", 0) == 0);
    NWNX_Tests_Report("inc_array", "at_str on a string element", Array_At_Str("jt_mix", 2) == "4");
    Array_Set_Str("jt_mix", 1, "x");
    NWNX_Tests_Report("inc_array", "set may change an element's type", Array_At_Str("jt_mix", 1) == "x");

    // --- insert bounds -------------------------------------------------------------------------
    Array_Insert_Int("jt_int", 0, 5);                          // [5,30,10,20]
    Array_Insert_Int("jt_int", 4, 40);                         // index == size appends: [5,30,10,20,40]
    Array_Insert_Int("jt_int", 2, 25);                         // [5,30,25,10,20,40]
    Array_Insert_Int("jt_int", -1, 99);
    Array_Insert_Int("jt_int", 7, 99);
    NWNX_Tests_Report("inc_array", "insert size", Array_Size("jt_int") == 6);
    NWNX_Tests_Report("inc_array", "insert at 0", Array_At_Int("jt_int", 0) == 5);
    NWNX_Tests_Report("inc_array", "insert in middle", Array_At_Int("jt_int", 2) == 25);
    NWNX_Tests_Report("inc_array", "insert at size appends", Array_At_Int("jt_int", 5) == 40);
    NWNX_Tests_Report("inc_array", "out-of-range insert ignored", Array_Find_Int("jt_int", 99) == INVALID_INDEX);

    // --- set: replaces only ----------------------------------------------------------------------
    Array_Set_Int("jt_int", 1, 31);
    Array_Set_Int("jt_int", 6, 99);                            // index == size: not an append
    Array_Set_Int("jt_int", -1, 99);
    NWNX_Tests_Report("inc_array", "set replaces", Array_At_Int("jt_int", 1) == 31);
    NWNX_Tests_Report("inc_array", "set out of range ignored", Array_Size("jt_int") == 6);

    // --- erase ---------------------------------------------------------------------------------------
    Array_Erase("jt_int", 0);                                  // [31,25,10,20,40]
    Array_Erase("jt_int", 5);
    Array_Erase("jt_int", -1);
    NWNX_Tests_Report("inc_array", "erase size", Array_Size("jt_int") == 5);
    NWNX_Tests_Report("inc_array", "erase shifts left", Array_At_Int("jt_int", 0) == 31);

    // --- sort (numeric for ints, type param ignored) ----------------------------------------------------
    Array_Clear("jt_sort");
    Array_PushBack_Int("jt_sort", 100);
    Array_PushBack_Int("jt_sort", 9);
    Array_PushBack_Int("jt_sort", 10);
    Array_SortAscending("jt_sort");                            // default type TYPE_STRING: still numeric
    s = IntToString(Array_At_Int("jt_sort", 0)) + "," + IntToString(Array_At_Int("jt_sort", 1)) + "," + IntToString(Array_At_Int("jt_sort", 2));
    NWNX_Tests_Report("inc_array", "sort ascending numeric", s == "9,10,100");
    Array_SortDescending("jt_sort", TYPE_INTEGER);
    s = IntToString(Array_At_Int("jt_sort", 0)) + "," + IntToString(Array_At_Int("jt_sort", 1)) + "," + IntToString(Array_At_Int("jt_sort", 2));
    NWNX_Tests_Report("inc_array", "sort descending", s == "100,10,9");

    // --- shuffle: same elements, no stray local --------------------------------------------------
    Array_Shuffle("jt_sort");
    NWNX_Tests_Report("inc_array", "shuffle keeps size", Array_Size("jt_sort") == 3);
    NWNX_Tests_Report("inc_array", "shuffle keeps elements", Array_At_Int("jt_sort", 0) + Array_At_Int("jt_sort", 1) + Array_At_Int("jt_sort", 2) == 119);
    NWNX_Tests_Report("inc_array", "shuffle writes no stray local", JsonGetType(GetLocalJson(oMod, "jt_sort")) == JSON_TYPE_NULL);

    // --- copy: replaces target, type included, independent ------------------------------------------
    Array_Clear("jt_copy");
    Array_PushBack_Str("jt_copy", "old");
    Array_Copy("jt_sort", "jt_copy");
    NWNX_Tests_Report("inc_array", "copy replaces target", Array_Size("jt_copy") == 3);
    NWNX_Tests_Report("inc_array", "copy takes values", Array_Contains_Int("jt_copy", 100) && !Array_Contains_Str("jt_copy", "old"));
    Array_Set_Int("jt_sort", 0, 1);
    Array_PushBack_Int("jt_sort", 2);
    NWNX_Tests_Report("inc_array", "copy independent (size)", Array_Size("jt_copy") == 3);
    NWNX_Tests_Report("inc_array", "copy independent (value)", Array_At_Int("jt_copy", 0) != 1);
    Array_Copy("jt_copy", "jt_copy");
    NWNX_Tests_Report("inc_array", "copy onto itself", Array_Size("jt_copy") == 3);
    Array_Clear("jt_empty");
    Array_Copy("jt_empty", "jt_copy");
    NWNX_Tests_Report("inc_array", "copy empty array", Array_Size("jt_copy") == 0);
    Array_PushBack_Str("jt_copy", "ok");
    NWNX_Tests_Report("inc_array", "push after copying an empty array", Array_At_Str("jt_copy", 0) == "ok");

    // --- resize: never grows ------------------------------------------------------------------
    Array_Resize("jt_int", 9);
    NWNX_Tests_Report("inc_array", "resize never grows", Array_Size("jt_int") == 5);
    Array_Resize("jt_int", 2);
    NWNX_Tests_Report("inc_array", "resize shrinks", Array_Size("jt_int") == 2);
    NWNX_Tests_Report("inc_array", "resize keeps front", Array_At_Int("jt_int", 1) == 25);
    Array_Resize("jt_int", -3);
    NWNX_Tests_Report("inc_array", "resize to 0", Array_Size("jt_int") == 0);

    // --- clear ---------------------------------------------------------------------------------------
    Array_PushBack_Int("jt_int", 1);
    Array_Clear("jt_int");
    NWNX_Tests_Report("inc_array", "clear empties", Array_Size("jt_int") == 0);
    Array_PushBack_Str("jt_int", "now a string");
    NWNX_Tests_Report("inc_array", "push after clear", Array_At_Str("jt_int", 0) == "now a string");
    NWNX_Tests_Report("inc_array", "at_int on a string element", Array_At_Int("jt_int", 0) == 0);

    // --- floats -------------------------------------------------------------------------------------------
    Array_Clear("jt_flt");
    Array_PushBack_Flt("jt_flt", 2.5);
    Array_PushBack_Flt("jt_flt", 4.0);
    NWNX_Tests_Report("inc_array", "float at", Array_At_Flt("jt_flt", 0) == 2.5);
    NWNX_Tests_Report("inc_array", "float find", Array_Find_Flt("jt_flt", 4.0) == 1);
    NWNX_Tests_Report("inc_array", "at_int on a float element", Array_At_Int("jt_flt", 1) == 0);

    // --- strings ------------------------------------------------------------------------------------------
    Array_Clear("jt_str");
    Array_PushBack_Str("jt_str", "b");
    Array_PushBack_Str("jt_str", "a");
    Array_SortAscending("jt_str");
    NWNX_Tests_Report("inc_array", "string sort", Array_At_Str("jt_str", 0) == "a");
    NWNX_Tests_Report("inc_array", "string find", Array_Find_Str("jt_str", "b") == 1);

    // --- objects ------------------------------------------------------------------------------------------
    Array_Clear("jt_obj");
    Array_PushBack_Obj("jt_obj", oMod);
    Array_PushBack_Obj("jt_obj", oArea);
    NWNX_Tests_Report("inc_array", "object at", Array_At_Obj("jt_obj", 1) == oArea);
    NWNX_Tests_Report("inc_array", "object find", Array_Find_Obj("jt_obj", oMod) == 0);
    NWNX_Tests_Report("inc_array", "object contains", Array_Contains_Obj("jt_obj", oArea));
    NWNX_Tests_Report("inc_array", "objects are stored as ObjectToString", Array_At_Str("jt_obj", 0) == ObjectToString(oMod));
    NWNX_Tests_Report("inc_array", "at_obj on an int element", Array_At_Obj("jt_sort", 0) == OBJECT_INVALID);

    // --- per-object storage --------------------------------------------------------------------------------
    Array_Clear("jt_int", oArea);
    Array_PushBack_Int("jt_int", 7, oArea);
    NWNX_Tests_Report("inc_array", "array on another object", Array_At_Int("jt_int", 0, oArea) == 7);
    NWNX_Tests_Report("inc_array", "module array untouched", Array_At_Str("jt_int", 0) == "now a string");
    Array_Clear("jt_int", oArea);

    // --- a malformed local is replaced -----------------------------------------------------------------------
    SetLocalJson(oMod, "json_array_jt_bad", JsonParse("{\"data\":[1,2,3]}"));
    NWNX_Tests_Report("inc_array", "malformed local is reset", Array_Size("jt_bad") == 0);

    Array_Clear("jt_int"); Array_Clear("jt_sort"); Array_Clear("jt_copy"); Array_Clear("jt_empty");
    Array_Clear("jt_flt"); Array_Clear("jt_str"); Array_Clear("jt_mix"); Array_Clear("jt_obj"); Array_Clear("jt_bad");
    WriteTimestampedLogEntry("inc_array unit test end.");
}
