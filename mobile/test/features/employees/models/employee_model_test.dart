import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/features/employees/models/employee_model.dart';

import '../../../helpers/sample_employees.dart';

void main() {
  group('Employee.fromJson', () {
    test('parses a complete API payload', () {
      final employee = Employee.fromJson(rawEmployeeJson());

      expect(employee.id, 1);
      expect(employee.employeeCode, 'EMP-1001');
      expect(employee.name, 'Aarav Sharma');
      expect(employee.email, 'aarav.sharma@nimbusforge.in');
      expect(employee.designation, 'Senior Software Engineer');
      expect(employee.department, 'Engineering');
      expect(employee.joiningDate, DateTime(2016, 6, 15));
      expect(employee.isActive, isTrue);
      expect(employee.isHighlighted, isTrue);
      expect(employee.yearsOfService, 10);
    });

    test('parses the non-highlighted boundary employee', () {
      final employee = Employee.fromJson(
        rawEmployeeJson(
          id: 2,
          isHighlighted: false,
          yearsOfService: 5,
          joiningDate: '2021-06-15',
        ),
      );

      expect(employee.isHighlighted, isFalse);
      expect(employee.yearsOfService, 5);
    });

    test('throws ParseException when a required field is missing', () {
      final payload = rawEmployeeJson()..remove('joining_date');

      expect(() => Employee.fromJson(payload), throwsA(isA<ParseException>()));
    });

    test('throws ParseException when a field has the wrong type', () {
      final payload = rawEmployeeJson()
        ..['is_active'] = 'yes';

      expect(() => Employee.fromJson(payload), throwsA(isA<ParseException>()));
    });

    test('throws ParseException when years_of_service is not an int', () {
      final payload = rawEmployeeJson()
        ..['years_of_service'] = 'ten';

      expect(() => Employee.fromJson(payload), throwsA(isA<ParseException>()));
    });

    test('throws ParseException when joining_date is not a valid date', () {
      final payload = rawEmployeeJson(joiningDate: 'not-a-date');

      expect(() => Employee.fromJson(payload), throwsA(isA<ParseException>()));
    });
  });

  group('Employee derived display values', () {
    test('initials use the first two name parts', () {
      expect(highlightedVeteran.initials, 'AS');
    });

    test('initials fall back to one letter for single-word names', () {
      final singleName = Employee.fromJson(
        rawEmployeeJson(name: 'Vikram', employeeCode: 'EMP-1099'),
      );

      expect(singleName.initials, 'V');
    });

    test('initials return a question mark for empty names', () {
      final employee = Employee.fromJson(rawEmployeeJson(name: '   '));

      expect(employee.initials, '?');
    });

    test('joiningDateFormatted renders as day month year', () {
      expect(highlightedVeteran.joiningDateFormatted, '15 Jun 2016');
      expect(leapDayJoiner.joiningDateFormatted, '29 Feb 2020');
    });
  });

  group('Employee equality', () {
    test('employees with the same fields are equal', () {
      final parsed = Employee.fromJson(rawEmployeeJson());

      expect(parsed, highlightedVeteran);
    });

    test('employees with different ids are not equal', () {
      final other = Employee.fromJson(rawEmployeeJson(id: 99));

      expect(other, isNot(highlightedVeteran));
    });
  });
}
