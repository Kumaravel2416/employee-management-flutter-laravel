import 'package:equatable/equatable.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/app_date_formatter.dart';

/// Domain model for one employee, parsed from the Laravel API response.
///
/// Holds only what the UI needs - including the pre-computed [isHighlighted]
/// flag and [yearsOfService]. The 5-year rule lives exclusively in the
/// backend `EmployeeService` (SPEC.md §5.1); this model never recomputes it.
///
/// Parsed by [fromJson]; unit tested in
/// `test/features/employees/models/employee_model_test.dart`.
final class Employee extends Equatable {
  /// Creates an immutable employee snapshot.
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.email,
    required this.designation,
    required this.department,
    required this.joiningDate,
    required this.isActive,
    required this.isHighlighted,
    required this.yearsOfService,
  });

  /// Parses one element of the API `data` array.
  ///
  /// Input: the decoded JSON object with snake_case keys. Output: an
  /// [Employee]. Throws [ParseException] on any missing or mistyped field so
  /// a contract change fails loudly at the service boundary instead of
  /// rendering broken data.
  factory Employee.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id'];
      final employeeCode = json['employee_code'];
      final name = json['name'];
      final email = json['email'];
      final designation = json['designation'];
      final department = json['department'];
      final joiningDate = json['joining_date'];
      final isActive = json['is_active'];
      final isHighlighted = json['is_highlighted'];
      final yearsOfService = json['years_of_service'];

      if (id is! int ||
          employeeCode is! String ||
          name is! String ||
          email is! String ||
          designation is! String ||
          department is! String ||
          joiningDate is! String ||
          isActive is! bool ||
          isHighlighted is! bool ||
          yearsOfService is! int) {
        throw const ParseException('The employee payload has an unexpected field type.');
      }

      final parsedJoiningDate = DateTime.tryParse(joiningDate);

      if (parsedJoiningDate == null) {
        throw ParseException('The joining_date "$joiningDate" is not a valid date.');
      }

      return Employee(
        id: id,
        employeeCode: employeeCode,
        name: name,
        email: email,
        designation: designation,
        department: department,
        joiningDate: parsedJoiningDate,
        isActive: isActive,
        isHighlighted: isHighlighted,
        yearsOfService: yearsOfService,
      );
    } on ParseException {
      rethrow;
    } catch (error) {
      throw ParseException('The employee payload is missing a required field: $error');
    }
  }

  /// Unique identifier from the database.
  final int id;

  /// Human-readable employee code, e.g. `EMP-1001`.
  final String employeeCode;

  /// Full display name.
  final String name;

  /// Work email (shown in details).
  final String email;

  /// Job title.
  final String designation;

  /// Team name.
  final String department;

  /// Joining date (date-only; time is ignored).
  final DateTime joiningDate;

  /// Whether the employee is currently employed.
  final bool isActive;

  /// Backend-computed 5-year highlight flag (SPEC.md §5.1).
  final bool isHighlighted;

  /// Backend-computed completed whole years of service.
  final int yearsOfService;

  /// Initials for the avatar: up to the first letters of the first two words
  /// of [name]. Falls back to '?' for empty names.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));

    if (words.isEmpty || words.first.isEmpty) {
      return '?';
    }

    final first = _firstLetter(words.first);

    if (words.length < 2) {
      return first;
    }

    final second = _firstLetter(words[1]);

    return second.isEmpty ? first : '$first$second';
  }

  /// First letter of a word, rune-safe for non-ASCII names; '' when empty.
  static String _firstLetter(String word) {
    if (word.runes.isEmpty) {
      return '';
    }

    return String.fromCharCode(word.runes.first).toUpperCase();
  }

  /// Joining date formatted as `15 Jan 2020` for cards and details.
  String get joiningDateFormatted => AppDateFormatter.formatDate(joiningDate);

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    name,
    email,
    designation,
    department,
    joiningDate,
    isActive,
    isHighlighted,
    yearsOfService,
  ];
}
