enum HistoryMode { reported, in_progress, completed, expired }

extension HistoryModeExt on HistoryMode {
  String get titleEn {
    switch (this) {
      case HistoryMode.reported:
        return 'reported';
      case HistoryMode.in_progress:
        return 'in_progress';
      case HistoryMode.completed:
        return 'completed';
      case HistoryMode.expired:
        return 'expired';
    }
  }

  String get title {
    switch (this) {
      case HistoryMode.reported:
        return 'จุดรายงานเหตุ';
      case HistoryMode.in_progress:
        return 'กำลังดำเนินการ';
      case HistoryMode.completed:
        return 'เสร็จสิ้น';
      case HistoryMode.expired:
        return 'หมดเวลา';
    }
  }

  String get leadingAsset {
    switch (this) {
      case HistoryMode.reported:
        return 'assets/images/mdi_fire-circle.png';
      case HistoryMode.in_progress:
        return 'assets/images/mdi_fire-circle-yellow.png';
      case HistoryMode.completed:
        return 'assets/images/mdi_fire-circle-green.png';
      case HistoryMode.expired:
        return 'assets/images/info.png';
    }
  }

  String get trailingAsset {
    switch (this) {
      case HistoryMode.reported:
        return 'assets/images/circle-alert.png';
      case HistoryMode.in_progress:
        return 'assets/images/clock-fading.png';
      case HistoryMode.completed:
        return 'assets/images/lucide-icon.png';
      case HistoryMode.expired:
        return 'assets/images/info.png';
    }
  }
}
