/// @addtogroup data Data
/// @brief Provides a number of data structures for NWN code to use (simulated arrays)
/// @{
/// @file inc_array.nss
///
/// Each array is a local json variable "json_array_<tag>" holding a plain json array, on obj (the module when
/// obj is OBJECT_INVALID). No database is used.
///
/// Elements keep their json type: ints as json ints, floats as json floats, strings as json strings, objects as
/// json strings holding ObjectToString(oObject). An array may hold mixed types.
///
/// Reads are type-checked on the element: Array_At_Int on an element that isn't a json int logs an ERROR and
/// returns the default (0, 0.0, "", OBJECT_INVALID), so a number stored with Array_PushBack_Str("5") reads as 0.
/// Array_Find_* / Array_Contains_* only match elements of their own json type (Find_Int(4) skips a float 4.0).
/// Objects are stored as strings, so Str and Obj can't tell each other's elements apart. Array_Sort* ignores its
/// type parameter: elements sort by their json type, so numeric strings sort as text.
///
/// Indexes are 0-based. Out of range:
///   Array_At_*      returns the default, silently
///   Array_Erase     does nothing, silently
///   Array_Insert_*  valid for 0 <= index <= size (index == size appends); otherwise logs a WARNING
///   Array_Set_*     valid for 0 <= index <  size (it replaces, never appends); otherwise logs a WARNING
///
/// Arrays are ordinary locals on their holder: they last as long as it does and go wherever its locals go. On a
/// player's item they are saved in the .bic, and CopyObject / CopyItem with local state copy them. Object elements
/// are ObjectToString ids, which mean nothing after a restart, so keep object arrays off items.

const int INVALID_INDEX = -1;

// Kept for nwnx_data compatibility (NWNX_DATA_TYPE_* and the sort functions' type parameter).
const int TYPE_FLOAT   = 0;
const int TYPE_INTEGER = 1;
const int TYPE_OBJECT  = 2;
const int TYPE_STRING  = 3;

const string JSON_ARRAY__VAR_PREFIX = "json_array_";

/// @defgroup data_array_at Array At
/// @brief Returns the element at the index.
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param index The index.
/// @return The element of associated type.
/// @{
string Array_At_Str(string tag, int index, object obj = OBJECT_INVALID);
float  Array_At_Flt(string tag, int index, object obj = OBJECT_INVALID);
int    Array_At_Int(string tag, int index, object obj = OBJECT_INVALID);
object Array_At_Obj(string tag, int index, object obj = OBJECT_INVALID);
/// @}


/// Clears the entire array, such that size==0.
void Array_Clear(string tag, object obj = OBJECT_INVALID);

/// @defgroup data_array_contains Array Contains
/// @brief Checks if array contains the element.
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param element The element.
/// @return TRUE if the collection contains the element.
/// @{
int Array_Contains_Flt(string tag, float  element, object obj = OBJECT_INVALID);
int Array_Contains_Int(string tag, int    element, object obj = OBJECT_INVALID);
int Array_Contains_Obj(string tag, object element, object obj = OBJECT_INVALID);
int Array_Contains_Str(string tag, string element, object obj = OBJECT_INVALID);
/// @}

/// Copies the array of name tag over the array of name otherTag (otherTag's old contents are replaced).
void Array_Copy(string tag, string otherTag, object obj = OBJECT_INVALID);

/// Erases the element at index, and shuffles any elements from index size-1 to index + 1 left.
void Array_Erase(string tag, int index, object obj = OBJECT_INVALID);

/// @defgroup data_array_find Array Find
/// @brief Get the index at which the element is located.
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param element The element.
/// @return Returns the index of the first match, or INVALID_INDEX.
/// @{
int Array_Find_Flt(string tag, float  element, object obj = OBJECT_INVALID);
int Array_Find_Int(string tag, int    element, object obj = OBJECT_INVALID);
int Array_Find_Obj(string tag, object element, object obj = OBJECT_INVALID);
int Array_Find_Str(string tag, string element, object obj = OBJECT_INVALID);
/// @}

/// @defgroup data_array_insert Array Insert
/// @brief Inserts the element at the index, where size >= index >= 0 (index == size appends).
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param index The index.
/// @param element The element.
/// @{
void Array_Insert_Flt(string tag, int index, float  element, object obj = OBJECT_INVALID);
void Array_Insert_Int(string tag, int index, int    element, object obj = OBJECT_INVALID);
void Array_Insert_Obj(string tag, int index, object element, object obj = OBJECT_INVALID);
void Array_Insert_Str(string tag, int index, string element, object obj = OBJECT_INVALID);
/// @}

/// @defgroup data_array_pushback Array Pushback
/// @brief Pushes an element to the back of the collection.
/// @remark Functionally identical to an insert at index size.
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param element The element.
/// @{
void Array_PushBack_Flt(string tag, float  element, object obj = OBJECT_INVALID);
void Array_PushBack_Int(string tag, int    element, object obj = OBJECT_INVALID);
void Array_PushBack_Obj(string tag, object element, object obj = OBJECT_INVALID);
void Array_PushBack_Str(string tag, string element, object obj = OBJECT_INVALID);
/// @}

/// Resizes the array. If the array is shrinking, it chops off elements at the end. It never grows.
void Array_Resize(string tag, int size, object obj = OBJECT_INVALID);

/// Reorders the array such each possible permutation of elements has equal probability of appearance.
void Array_Shuffle(string tag, object obj = OBJECT_INVALID);

/// Returns the size of the array.
int Array_Size(string tag, object obj = OBJECT_INVALID);

/// Sorts the collection in ascending order. type is kept for compatibility and ignored: elements sort by their json type.
void Array_SortAscending(string tag, int type = TYPE_STRING, object obj = OBJECT_INVALID);

/// Sorts the collection in descending order. type is kept for compatibility and ignored: elements sort by their json type.
void Array_SortDescending(string tag, int type = TYPE_STRING, object obj = OBJECT_INVALID);

/// @defgroup data_array_set Array Set
/// @brief Sets the element at the index, where size > index >= 0.
/// @ingroup data
/// @param obj The object.
/// @param tag The tag.
/// @param index The index.
/// @param element The element.
/// @{
void Array_Set_Flt(string tag, int index, float  element, object obj = OBJECT_INVALID);
void Array_Set_Int(string tag, int index, int    element, object obj = OBJECT_INVALID);
void Array_Set_Obj(string tag, int index, object element, object obj = OBJECT_INVALID);
void Array_Set_Str(string tag, int index, string element, object obj = OBJECT_INVALID);
/// @}

/// @}

//
// Local Utility Functions.
//

// The object that holds the arrays: obj, or the module when obj is OBJECT_INVALID.
object ArrayJson_GetHolder(object obj)
{
    return obj == OBJECT_INVALID ? GetModule() : obj;
}

// "int", "string", ... for log messages.
string ArrayJson_GetTypeName(int nJsonType)
{
    switch (nJsonType)
    {
        case JSON_TYPE_NULL:    return "null";
        case JSON_TYPE_OBJECT:  return "json object";
        case JSON_TYPE_ARRAY:   return "array";
        case JSON_TYPE_STRING:  return "string";
        case JSON_TYPE_INTEGER: return "int";
        case JSON_TYPE_FLOAT:   return "float";
        case JSON_TYPE_BOOL:    return "bool";
    }
    return "unknown";
}

// Get the json array for tag on obj, creating (and storing) an empty one if there is none.
json ArrayJson_GetOrCreate(string tag, object obj = OBJECT_INVALID)
{
    obj = ArrayJson_GetHolder(obj);

    json jArray = GetLocalJson(obj, JSON_ARRAY__VAR_PREFIX + tag);
    if (JsonGetType(jArray) == JSON_TYPE_ARRAY)
        return jArray;

    if (JsonGetType(jArray) != JSON_TYPE_NULL)
    {
        WriteTimestampedLogEntry("WARNING: inc_array: local <" + JSON_ARRAY__VAR_PREFIX + tag + "> is not a json array ("
            + JsonDump(jArray) + "). Replacing it with an empty array.");
    }

    jArray = JsonArray();
    SetLocalJson(obj, JSON_ARRAY__VAR_PREFIX + tag, jArray);
    return jArray;
}

// Store the json array for tag on obj.
void ArrayJson_Save(string tag, json jArray, object obj = OBJECT_INVALID)
{
    SetLocalJson(ArrayJson_GetHolder(obj), JSON_ARRAY__VAR_PREFIX + tag, jArray);
}

// The element at index if it is of json type nJsonType; json null when index is out of range (silently) or the
// element is another type (logs "can't get <wanted> from a <found> element").
json ArrayJson_GetElement(string tag, int index, int nJsonType, object obj)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);

    if (index < 0 || index >= JsonGetLength(jArray))
        return JsonNull();

    json jValue = JsonArrayGet(jArray, index);
    int nFound  = JsonGetType(jValue);
    if (nFound != nJsonType)
    {
        WriteTimestampedLogEntry("ERROR: inc_array: can't get " + ArrayJson_GetTypeName(nJsonType) + " from a "
            + ArrayJson_GetTypeName(nFound) + " element (array <" + tag + ">, index " + IntToString(index) + ").");
        return JsonNull();
    }

    return jValue;
}

// Index of the first element equal to jElement and of jElement's json type, or INVALID_INDEX.
// (JsonFind treats 4 and 4.0 as equal, so matches of the other number type are skipped.)
int Array_Find_Element(string tag, json jElement, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);
    int nType   = JsonGetType(jElement);
    int nLength = JsonGetLength(jArray);
    int nNth;

    for (nNth = 0; nNth < nLength; nNth++)
    {
        json jIndex = JsonFind(jArray, jElement, nNth);
        if (JsonGetType(jIndex) != JSON_TYPE_INTEGER)
            return INVALID_INDEX;

        int nIndex = JsonGetInt(jIndex);
        if (JsonGetType(JsonArrayGet(jArray, nIndex)) == nType)
            return nIndex;
    }

    return INVALID_INDEX;
}

// Insert jElement at index (0 <= index <= size; index == size appends).
void Array_Insert_Element(string tag, int index, json jElement, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);
    int nLength = JsonGetLength(jArray);

    if (index < 0 || index > nLength)
    {
        WriteTimestampedLogEntry("WARNING: inc_array: insert index " + IntToString(index) + " is out of range for array <"
            + tag + "> of size " + IntToString(nLength) + ". Nothing inserted.");
        return;
    }

    // The engine appends only with -1: JsonArrayInsertInplace(j, x, JsonGetLength(j)) turns j into json null.
    JsonArrayInsertInplace(jArray, jElement, index == nLength ? -1 : index);
    ArrayJson_Save(tag, jArray, obj);
}

// Replace the element at index (0 <= index < size) with jElement.
void Array_Set_Element(string tag, int index, json jElement, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);
    int nLength = JsonGetLength(jArray);

    if (index < 0 || index >= nLength)
    {
        WriteTimestampedLogEntry("WARNING: inc_array: set index " + IntToString(index) + " is out of range for array <"
            + tag + "> of size " + IntToString(nLength) + ". Nothing set (use Array_PushBack_* or Array_Insert_* to add).");
        return;
    }

    JsonArraySetInplace(jArray, index, jElement);
    ArrayJson_Save(tag, jArray, obj);
}


////////////////////////////////////////////////////////////////////////////////
// return the value contained in location "index"
string Array_At_Str(string tag, int index, object obj = OBJECT_INVALID)
{
    json jValue = ArrayJson_GetElement(tag, index, JSON_TYPE_STRING, obj);
    return JsonGetType(jValue) == JSON_TYPE_NULL ? "" : JsonGetString(jValue);
}

float Array_At_Flt(string tag, int index, object obj = OBJECT_INVALID)
{
    json jValue = ArrayJson_GetElement(tag, index, JSON_TYPE_FLOAT, obj);
    return JsonGetType(jValue) == JSON_TYPE_NULL ? 0.0 : JsonGetFloat(jValue);
}

int Array_At_Int(string tag, int index, object obj = OBJECT_INVALID)
{
    json jValue = ArrayJson_GetElement(tag, index, JSON_TYPE_INTEGER, obj);
    return JsonGetType(jValue) == JSON_TYPE_NULL ? 0 : JsonGetInt(jValue);
}

object Array_At_Obj(string tag, int index, object obj = OBJECT_INVALID)
{
    json jValue = ArrayJson_GetElement(tag, index, JSON_TYPE_STRING, obj);
    return JsonGetType(jValue) == JSON_TYPE_NULL ? OBJECT_INVALID : StringToObject(JsonGetString(jValue));
}

////////////////////////////////////////////////////////////////////////////////
void Array_Clear(string tag, object obj = OBJECT_INVALID)
{
    ArrayJson_Save(tag, JsonArray(), obj);
}

////////////////////////////////////////////////////////////////////////////////
// Return true/value (1/0) if the array contains the value "element"
int Array_Contains_Str(string tag, string element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonString(element), obj) != INVALID_INDEX;
}

int Array_Contains_Flt(string tag, float element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonFloat(element), obj) != INVALID_INDEX;
}

int Array_Contains_Int(string tag, int element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonInt(element), obj) != INVALID_INDEX;
}

int Array_Contains_Obj(string tag, object element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonString(ObjectToString(element)), obj) != INVALID_INDEX;
}

////////////////////////////////////////////////////////////////////////////////
// Replace otherTag with a copy of tag. Copying an array onto itself does nothing.
void Array_Copy(string tag, string otherTag, object obj = OBJECT_INVALID)
{
    if (tag == otherTag)
        return;

    json jSource = ArrayJson_GetOrCreate(tag, obj);

    // JsonArrayGetRange builds a new array, so the two locals never share one value.
    // (GetRange(0, -1) on an empty array isn't a range, so build that one directly.)
    json jCopy = JsonGetLength(jSource) == 0 ? JsonArray() : JsonArrayGetRange(jSource, 0, -1);

    ArrayJson_Save(otherTag, jCopy, obj);
}

////////////////////////////////////////////////////////////////////////////////
void Array_Erase(string tag, int index, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);

    // Silently fail if "index" is outside the range of valid indices.
    if (index < 0 || index >= JsonGetLength(jArray))
        return;

    JsonArrayDelInplace(jArray, index);
    ArrayJson_Save(tag, jArray, obj);
}

////////////////////////////////////////////////////////////////////////////////
// return the index in the array containing "element"
// if not found, return INVALID_INDEX
int Array_Find_Str(string tag, string element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonString(element), obj);
}

int Array_Find_Flt(string tag, float element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonFloat(element), obj);
}

int Array_Find_Int(string tag, int element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonInt(element), obj);
}

int Array_Find_Obj(string tag, object element, object obj = OBJECT_INVALID)
{
    return Array_Find_Element(tag, JsonString(ObjectToString(element)), obj);
}

////////////////////////////////////////////////////////////////////////////////
// Insert a new element into position 'index' (0 <= index <= size; index == size appends).
// Anything else logs a warning and inserts nothing (no sparse arrays).
void Array_Insert_Str(string tag, int index, string element, object obj = OBJECT_INVALID)
{
    Array_Insert_Element(tag, index, JsonString(element), obj);
}

void Array_Insert_Flt(string tag, int index, float element, object obj = OBJECT_INVALID)
{
    Array_Insert_Element(tag, index, JsonFloat(element), obj);
}

void Array_Insert_Int(string tag, int index, int element, object obj = OBJECT_INVALID)
{
    Array_Insert_Element(tag, index, JsonInt(element), obj);
}

void Array_Insert_Obj(string tag, int index, object element, object obj = OBJECT_INVALID)
{
    Array_Insert_Element(tag, index, JsonString(ObjectToString(element)), obj);
}

////////////////////////////////////////////////////////////////////////////////
// Insert a new element at the end of the array.
void Array_PushBack_Element(string tag, json jElement, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);
    JsonArrayInsertInplace(jArray, jElement);
    ArrayJson_Save(tag, jArray, obj);
}

void Array_PushBack_Str(string tag, string element, object obj = OBJECT_INVALID)
{
    Array_PushBack_Element(tag, JsonString(element), obj);
}

void Array_PushBack_Flt(string tag, float element, object obj = OBJECT_INVALID)
{
    Array_PushBack_Element(tag, JsonFloat(element), obj);
}

void Array_PushBack_Int(string tag, int element, object obj = OBJECT_INVALID)
{
    Array_PushBack_Element(tag, JsonInt(element), obj);
}

void Array_PushBack_Obj(string tag, object element, object obj = OBJECT_INVALID)
{
    Array_PushBack_Element(tag, JsonString(ObjectToString(element)), obj);
}

////////////////////////////////////////////////////////////////////////////////
// Cuts the array off at size 'size'.  Elements beyond size are removed. It never grows.
void Array_Resize(string tag, int size, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);
    int nLength = JsonGetLength(jArray);

    if (size < 0)
        size = 0;

    if (size >= nLength)
        return;

    // Delete from the end: no elements move, and size == 0 needs no special case.
    int i;
    for (i = nLength - 1; i >= size; i--)
    {
        JsonArrayDelInplace(jArray, i);
    }

    ArrayJson_Save(tag, jArray, obj);
}

////////////////////////////////////////////////////////////////////////////////
// JsonArrayTransform has no in-place variant; it returns a shuffled/sorted copy.
void Array_Shuffle(string tag, object obj = OBJECT_INVALID)
{
    json jArray = ArrayJson_GetOrCreate(tag, obj);

    if (JsonGetLength(jArray) <= 1)
        return; // Nothing to shuffle

    ArrayJson_Save(tag, JsonArrayTransform(jArray, JSON_ARRAY_SHUFFLE), obj);
}

////////////////////////////////////////////////////////////////////////////////
int Array_Size(string tag, object obj = OBJECT_INVALID)
{
    return JsonGetLength(ArrayJson_GetOrCreate(tag, obj));
}

////////////////////////////////////////////////////////////////////////////////
// Sort the array by value according to 'direction' (ASC or DESC).
// type is kept for compatibility and ignored: elements keep their json type, so ints and floats
// sort numerically and strings (and objects, stored as ObjectToString) sort as strings. Mixed types sort by json rules.
void Array_Sort(string tag, string dir = "ASC", int type = TYPE_STRING, object obj = OBJECT_INVALID)
{
    string sDirection = GetStringUpperCase(dir);
    if ( ! (sDirection == "ASC" || sDirection == "DESC") ) {
        WriteTimestampedLogEntry("WARNING: inc_array: invalid sort direction <" + sDirection + "> supplied. Defaulting to ASC.");
        sDirection = "ASC";
    }

    json jArray = ArrayJson_GetOrCreate(tag, obj);

    if (JsonGetLength(jArray) <= 1)
        return; // Nothing to do

    int nTransform = (sDirection == "ASC") ? JSON_ARRAY_SORT_ASCENDING : JSON_ARRAY_SORT_DESCENDING;
    ArrayJson_Save(tag, JsonArrayTransform(jArray, nTransform), obj);
}

void Array_SortAscending(string tag, int type = TYPE_STRING, object obj = OBJECT_INVALID)
{
    Array_Sort(tag, "ASC", type, obj);
}

void Array_SortDescending(string tag, int type = TYPE_STRING, object obj = OBJECT_INVALID)
{
    Array_Sort(tag, "DESC", type, obj);
}


////////////////////////////////////////////////////////////////////////////////
// Set the value of array index 'index' to 'element' (0 <= index < size).
// It only replaces: an index out of range logs a warning and sets nothing.
void Array_Set_Str(string tag, int index, string element, object obj = OBJECT_INVALID)
{
    Array_Set_Element(tag, index, JsonString(element), obj);
}

void Array_Set_Flt(string tag, int index, float element, object obj = OBJECT_INVALID)
{
    Array_Set_Element(tag, index, JsonFloat(element), obj);
}

void Array_Set_Int(string tag, int index, int element, object obj = OBJECT_INVALID)
{
    Array_Set_Element(tag, index, JsonInt(element), obj);
}

void Array_Set_Obj(string tag, int index, object element, object obj = OBJECT_INVALID)
{
    Array_Set_Element(tag, index, JsonString(ObjectToString(element)), obj);
}

void Array_Debug_Dump(string tag, string title = "xxx", object obj = OBJECT_INVALID)
{
    if (title != "xxx") {
        WriteTimestampedLogEntry("== " + title + " ======================================");
    }

    json jArray = ArrayJson_GetOrCreate(tag, obj);
    int nLength = JsonGetLength(jArray);

    WriteTimestampedLogEntry("Array tag = " + tag + ", length = " + IntToString(nLength));

    int i;
    for (i = 0; i < nLength; i++) {
        json jElement = JsonArrayGet(jArray, i);
        int nType     = JsonGetType(jElement);
        string sValue;

        switch (nType) {
            case JSON_TYPE_INTEGER: sValue = IntToString(JsonGetInt(jElement));     break;
            case JSON_TYPE_FLOAT:   sValue = FloatToString(JsonGetFloat(jElement)); break;
            case JSON_TYPE_STRING:  sValue = JsonGetString(jElement);               break;   // strings and objects
            default:                sValue = JsonDump(jElement);                    break;
        }

        WriteTimestampedLogEntry(tag + "[" + IntToString(i) + "] = " + ArrayJson_GetTypeName(nType) + ": " + sValue);
    }
}
