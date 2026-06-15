import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Vietnamese Material Localizations
/// Provides localized strings for Material widgets when using Vietnamese locale
class VietnameseMaterialLocalizations extends DefaultMaterialLocalizations {
  const VietnameseMaterialLocalizations();

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _VietnameseMaterialLocalizationsDelegate();

  @override
  String get okButtonLabel => 'Đồng ý';

  @override
  String get cancelButtonLabel => 'Hủy';

  @override
  String get closeButtonLabel => 'Đóng';

  @override
  String get continueButtonLabel => 'Tiếp tục';

  @override
  String get copyButtonLabel => 'Sao chép';

  @override
  String get cutButtonLabel => 'Cắt';

  @override
  String get pasteButtonLabel => 'Dán';

  @override
  String get selectAllButtonLabel => 'Chọn tất cả';

  @override
  String get viewLicensesButtonLabel => 'Xem giấy phép';

  @override
  String get anteMeridiemAbbreviation => 'SA';

  @override
  String get postMeridiemAbbreviation => 'CH';

  @override
  String get searchFieldLabel => 'Tìm kiếm';

  @override
  String get alertDialogLabel => 'Thông báo';

  @override
  String get modalBarrierDismissLabel => 'Đóng';

  @override
  String get drawerLabel => 'Menu điều hướng';

  @override
  String get popupMenuLabel => 'Menu';

  @override
  String get dialogLabel => 'Hộp thoại';

  @override
  String get reorderItemDown => 'Di chuyển xuống';

  @override
  String get reorderItemUp => 'Di chuyển lên';

  @override
  String get reorderItemLeft => 'Di chuyển sang trái';

  @override
  String get reorderItemRight => 'Di chuyển sang phải';

  @override
  String get reorderItemToEnd => 'Di chuyển xuống cuối';

  @override
  String get reorderItemToStart => 'Di chuyển lên đầu';

  @override
  String get expandedIconTapHint => 'Thu gọn';

  @override
  String get collapsedIconTapHint => 'Mở rộng';

  @override
  String get refreshIndicatorSemanticLabel => 'Làm mới';

  @override
  String get moreButtonTooltip => 'Thêm';

  @override
  String get backButtonTooltip => 'Quay lại';

  @override
  String get closeButtonTooltip => 'Đóng';

  @override
  String get deleteButtonTooltip => 'Xóa';

  @override
  String get nextMonthTooltip => 'Tháng sau';

  @override
  String get previousMonthTooltip => 'Tháng trước';

  @override
  String get nextPageTooltip => 'Trang sau';

  @override
  String get previousPageTooltip => 'Trang trước';

  @override
  String get firstPageTooltip => 'Trang đầu';

  @override
  String get lastPageTooltip => 'Trang cuối';

  @override
  String get showMenuTooltip => 'Hiển thị menu';

  @override
  String get signedInLabel => 'Đã đăng nhập';

  @override
  String get hideAccountsLabel => 'Ẩn tài khoản';

  @override
  String get showAccountsLabel => 'Hiện tài khoản';

  @override
  String aboutListTileTitle(String applicationName) => 'Giới thiệu $applicationName';

  @override
  String get licensesPageTitle => 'Giấy phép';

  @override
  String licensesPackageDetailText(int licenseCount) {
    if (licenseCount == 0) {
      return 'Không có giấy phép.';
    }
    return '$licenseCount giấy phép';
  }

  @override
  String pageRowsInfoTitle(int firstRow, int lastRow, int rowCount, bool rowCountIsApproximate) {
    return rowCountIsApproximate
        ? '$firstRow–$lastRow của khoảng $rowCount'
        : '$firstRow–$lastRow của $rowCount';
  }

  @override
  String get rowsPerPageTitle => 'Hàng mỗi trang:';

  @override
  String selectedRowCountTitle(int selectedRowCount) {
    if (selectedRowCount == 0) {
      return 'Không có mục nào được chọn';
    }
    return 'Đã chọn $selectedRowCount mục';
  }

  @override
  String tabLabel({required int tabIndex, required int tabCount}) {
    return 'Tab $tabIndex trong $tabCount';
  }

  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) {
    return alwaysUse24HourFormat 
        ? TimeOfDayFormat.HH_colon_mm 
        : TimeOfDayFormat.h_colon_mm_space_a;
  }

  @override
  String get timePickerHourLabel => 'Giờ';

  @override
  String get timePickerMinuteLabel => 'Phút';

  @override
  String get timePickerInputHelpText => 'Nhập thời gian';

  @override
  String get invalidTimeLabel => 'Thời gian không hợp lệ';

  @override
  String get dateInputLabel => 'Nhập ngày';

  @override
  String get dateRangeStartLabel => 'Ngày bắt đầu';

  @override
  String get dateRangeEndLabel => 'Ngày kết thúc';

  @override
  String get invalidDateFormatLabel => 'Định dạng không hợp lệ.';

  @override
  String get invalidDateRangeLabel => 'Khoảng thời gian không hợp lệ.';

  @override
  String get dateOutOfRangeLabel => 'Ngoài phạm vi.';

  @override
  String get saveButtonLabel => 'Lưu';

  @override
  String get datePickerHelpText => 'Chọn ngày';

  @override
  String get dateRangePickerHelpText => 'Chọn khoảng thời gian';

  @override
  String get calendarModeButtonLabel => 'Chuyển sang lịch';

  @override
  String get inputDateModeButtonLabel => 'Chuyển sang nhập liệu';

  @override
  String get unspecifiedDate => 'Ngày';

  @override
  String get unspecifiedDateRange => 'Khoảng ngày';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyAltGraph => 'AltGr';

  @override
  String get keyboardKeyBackspace => 'Xóa lùi';

  @override
  String get keyboardKeyCapsLock => 'Caps Lock';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Xóa';

  @override
  String get keyboardKeyEject => 'Eject';

  @override
  String get keyboardKeyEnd => 'End';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyInsert => 'Insert';

  @override
  String get keyboardKeyMeta => 'Meta';

  @override
  String get keyboardKeyNumLock => 'Num Lock';

  @override
  String get keyboardKeyNumpad1 => 'Num 1';

  @override
  String get keyboardKeyNumpad2 => 'Num 2';

  @override
  String get keyboardKeyNumpad3 => 'Num 3';

  @override
  String get keyboardKeyNumpad4 => 'Num 4';

  @override
  String get keyboardKeyNumpad5 => 'Num 5';

  @override
  String get keyboardKeyNumpad6 => 'Num 6';

  @override
  String get keyboardKeyNumpad7 => 'Num 7';

  @override
  String get keyboardKeyNumpad8 => 'Num 8';

  @override
  String get keyboardKeyNumpad9 => 'Num 9';

  @override
  String get keyboardKeyNumpad0 => 'Num 0';

  @override
  String get keyboardKeyNumpadAdd => 'Num +';

  @override
  String get keyboardKeyNumpadComma => 'Num ,';

  @override
  String get keyboardKeyNumpadDecimal => 'Num .';

  @override
  String get keyboardKeyNumpadDivide => 'Num /';

  @override
  String get keyboardKeyNumpadEnter => 'Num Enter';

  @override
  String get keyboardKeyNumpadEqual => 'Num =';

  @override
  String get keyboardKeyNumpadMultiply => 'Num *';

  @override
  String get keyboardKeyNumpadParenLeft => 'Num (';

  @override
  String get keyboardKeyNumpadParenRight => 'Num )';

  @override
  String get keyboardKeyNumpadSubtract => 'Num -';

  @override
  String get keyboardKeyPageDown => 'PgDown';

  @override
  String get keyboardKeyPageUp => 'PgUp';

  @override
  String get keyboardKeyPower => 'Nguồn';

  @override
  String get keyboardKeyPowerOff => 'Tắt nguồn';

  @override
  String get keyboardKeyPrintScreen => 'Print Screen';

  @override
  String get keyboardKeyScrollLock => 'Scroll Lock';

  @override
  String get keyboardKeySelect => 'Select';

  @override
  String get keyboardKeySpace => 'Dấu cách';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get menuBarMenuLabel => 'Menu thanh';

  @override
  String get bottomSheetLabel => 'Bảng dưới';

  @override
  String get currentDateLabel => 'Hôm nay';

  @override
  String get scrimLabel => 'Màn che';

  @override
  String scrimOnTapHint(String modalRouteContentName) => 'Đóng $modalRouteContentName';

  @override
  String get keyboardKeyChannelDown => 'Kênh trước';

  @override
  String get keyboardKeyChannelUp => 'Kênh sau';

  @override
  String get keyboardKeyFn => 'Fn';

  @override
  String get keyboardKeyMetaMacOs => 'Command';

  @override
  String get keyboardKeyMetaWindows => 'Win';
}

class _VietnameseMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _VietnameseMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'vi';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return SynchronousFuture<MaterialLocalizations>(
      const VietnameseMaterialLocalizations(),
    );
  }

  @override
  bool shouldReload(_VietnameseMaterialLocalizationsDelegate old) => false;
}

/// Vietnamese Cupertino Localizations
class VietnameseCupertinoLocalizations extends DefaultCupertinoLocalizations {
  const VietnameseCupertinoLocalizations();

  static const LocalizationsDelegate<CupertinoLocalizations> delegate =
      _VietnameseCupertinoLocalizationsDelegate();

  @override
  String get alertDialogLabel => 'Thông báo';

  @override
  String get anteMeridiemAbbreviation => 'SA';

  @override
  String get postMeridiemAbbreviation => 'CH';

  @override
  String get copyButtonLabel => 'Sao chép';

  @override
  String get cutButtonLabel => 'Cắt';

  @override
  String get pasteButtonLabel => 'Dán';

  @override
  String get selectAllButtonLabel => 'Chọn tất cả';

  @override
  String get searchTextFieldPlaceholderLabel => 'Tìm kiếm';

  @override
  String get modalBarrierDismissLabel => 'Đóng';

  @override
  String tabSemanticsLabel({required int tabIndex, required int tabCount}) {
    return 'Tab $tabIndex trong $tabCount';
  }

  @override
  String timerPickerHourLabel(int hour) => 'giờ';

  @override
  String timerPickerMinuteLabel(int minute) => 'phút';

  @override
  String timerPickerSecondLabel(int second) => 'giây';

  @override
  String get todayLabel => 'Hôm nay';

  @override
  String get noSpellCheckReplacementsLabel => 'Không có thay thế nào';

  @override
  String datePickerYear(int yearIndex) => yearIndex.toString();

  @override
  String datePickerMonth(int monthIndex) {
    const months = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];
    return months[monthIndex - 1];
  }

  @override
  String datePickerDayOfMonth(int dayIndex, [int? weekDay]) => dayIndex.toString();

  @override
  String datePickerMediumDate(DateTime date) {
    final weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return '${weekdays[date.weekday - 1]}, ${date.day} Tháng ${date.month}';
  }

  @override
  DatePickerDateOrder get datePickerDateOrder => DatePickerDateOrder.dmy;
}

class _VietnameseCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _VietnameseCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'vi';

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return SynchronousFuture<CupertinoLocalizations>(
      const VietnameseCupertinoLocalizations(),
    );
  }

  @override
  bool shouldReload(_VietnameseCupertinoLocalizationsDelegate old) => false;
}
