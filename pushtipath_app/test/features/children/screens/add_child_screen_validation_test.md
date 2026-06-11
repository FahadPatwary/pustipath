# Add Child Screen Validation Test

## Test Scenarios for Task 4.4

### Sub-task 4.4.1: Name Validation
**Test Case 1: Empty Name**
- Steps:
  1. Navigate to Add Child screen
  2. Leave name field empty
  3. Select gender
  4. Select date of birth
  5. Tap "সংরক্ষণ করুন" button
- Expected Result: Error message "শিশুর নাম প্রয়োজন" should appear below the name field

**Test Case 2: Whitespace-only Name**
- Steps:
  1. Navigate to Add Child screen
  2. Enter only spaces in name field
  3. Select gender
  4. Select date of birth
  5. Tap "সংরক্ষণ করুন" button
- Expected Result: Error message "শিশুর নাম প্রয়োজন" should appear below the name field

**Test Case 3: Valid Name**
- Steps:
  1. Navigate to Add Child screen
  2. Enter a valid name (e.g., "রহিম")
  3. Select gender
  4. Select date of birth
  5. Tap "সংরক্ষণ করুন" button
- Expected Result: No error for name field, child should be saved successfully

### Sub-task 4.4.2: Date of Birth Validation (Not in Future)
**Test Case 4: No Date Selected**
- Steps:
  1. Navigate to Add Child screen
  2. Enter valid name
  3. Select gender
  4. Do not select date of birth
  5. Tap "সংরক্ষণ করুন" button
- Expected Result: SnackBar with message "দয়া করে জন্ম তারিখ নির্বাচন করুন" should appear

**Test Case 5: Future Date (Prevented by DatePicker)**
- Steps:
  1. Navigate to Add Child screen
  2. Tap on date of birth field
  3. Try to select a future date
- Expected Result: DatePicker should not allow selecting dates after today (lastDate: DateTime.now())

**Test Case 6: Valid Past Date**
- Steps:
  1. Navigate to Add Child screen
  2. Enter valid name
  3. Select gender
  4. Select a valid past date
  5. Tap "সংরক্ষণ করুন" button
- Expected Result: Child should be saved successfully

### Sub-task 4.4.3: Weight Validation (Anthropometric Input Screen)
**Test Case 7: Empty Weight**
- Steps:
  1. Navigate to Scan Entry screen
  2. Select a child
  3. Tap "স্ক্যান শুরু করুন"
  4. Leave weight field empty
  5. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "ওজন প্রয়োজন" should appear below the weight field

**Test Case 8: Zero Weight**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter "0" in weight field
  3. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "ওজন ০ এর বেশি হতে হবে" should appear

**Test Case 9: Negative Weight**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter "-5" in weight field
  3. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "ওজন ০ এর বেশি হতে হবে" should appear

**Test Case 10: Weight Below Minimum (< 1 kg)**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter "0.5" in weight field
  3. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "ওজন ১-৫০ কেজির মধ্যে হতে হবে" should appear

**Test Case 11: Weight Above Maximum (> 50 kg)**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter "51" in weight field
  3. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "ওজন ১-৫০ কেজির মধ্যে হতে হবে" should appear

**Test Case 12: Valid Weight**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter "10.5" in weight field
  3. Tap "ছবি তোলায় যান" button
- Expected Result: No error for weight field, should proceed to next screen

### Sub-task 4.4.4: Height Validation (Anthropometric Input Screen)
**Test Case 13: Empty Height (Optional Field)**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Leave height field empty
  4. Tap "ছবি তোলায় যান" button
- Expected Result: No error, should proceed to next screen (height is optional)

**Test Case 14: Zero Height**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Enter "0" in height field
  4. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "উচ্চতা ০ এর বেশি হতে হবে" should appear

**Test Case 15: Negative Height**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Enter "-10" in height field
  4. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "উচ্চতা ০ এর বেশি হতে হবে" should appear

**Test Case 16: Height Below Minimum (< 30 cm)**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Enter "29" in height field
  4. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "উচ্চতা ৩০-১৫০ সেমির মধ্যে হতে হবে" should appear

**Test Case 17: Height Above Maximum (> 150 cm)**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Enter "151" in height field
  4. Tap "ছবি তোলায় যান" button
- Expected Result: Error message "উচ্চতা ৩০-১৫০ সেমির মধ্যে হতে হবে" should appear

**Test Case 18: Valid Height**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Enter valid weight
  3. Enter "75.5" in height field
  4. Tap "ছবি তোলায় যান" button
- Expected Result: No error for height field, should proceed to next screen

### Sub-task 4.4.5: Test with Invalid Inputs
**Test Case 19: Multiple Invalid Fields**
- Steps:
  1. Navigate to Add Child screen
  2. Leave name field empty
  3. Do not select date of birth
  4. Tap "সংরক্ষণ করুন" button
- Expected Result: Error message for name field should appear first

**Test Case 20: Non-numeric Weight**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Try to enter "abc" in weight field
- Expected Result: Input should be prevented by input formatter (only allows numbers and decimal point)

**Test Case 21: Non-numeric Height**
- Steps:
  1. Navigate to Anthropometric Input screen
  2. Try to enter "xyz" in height field
- Expected Result: Input should be prevented by input formatter (only allows numbers and decimal point)

## Test Results

### Automated Tests
- ✅ ValidationUtils.validateRequired - All tests passed
- ✅ ValidationUtils.validateWeight - All tests passed
- ✅ ValidationUtils.validateHeight - All tests passed

### Manual UI Tests
To be executed by QA team or developer:
- [ ] Test Case 1-3: Name Validation
- [ ] Test Case 4-6: Date of Birth Validation
- [ ] Test Case 7-12: Weight Validation
- [ ] Test Case 13-18: Height Validation
- [ ] Test Case 19-21: Invalid Inputs

## Notes
- The date picker already prevents future dates by setting `lastDate: DateTime.now()`
- Additional validation in the save method checks if the selected date is in the future
- Weight and height fields use input formatters to prevent non-numeric input
- Height field is optional, so empty values are allowed
- Weight field is required, so empty values show an error
