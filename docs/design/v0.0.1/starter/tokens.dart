/// 메디니스 모바일 앱 — 디자인 토큰
///
/// `front/app/globals.css` 의 `@theme` 블록에서 그대로 이식.
/// 새 색을 만들지 말고 여기 있는 값만 사용.
library;

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
// Color
// ─────────────────────────────────────────────────────────────

abstract final class MediColors {
  // brand
  static const brand50 = Color(0xFFF0F4FF);
  static const brand100 = Color(0xFFDDE6FF);
  static const brand300 = Color(0xFF97B5FF);
  static const brand500 = Color(0xFF476CFF); // 주 브랜드
  static const brand600 = Color(0xFF3554CC);

  // mgray (중립)
  static const gray50 = Color(0xFFFBFBFB);
  static const gray100 = Color(0xFFF3F3F3);
  static const gray200 = Color(0xFFE3E3E3); // 기본 테두리
  static const gray300 = Color(0xFFD6D6D6);
  static const gray400 = Color(0xFFCFCFCF);
  static const gray500 = Color(0xFF9F9F9F);
  static const gray600 = Color(0xFF6E6E6E);
  static const gray700 = Color(0xFF3E3E3E);
  static const gray800 = Color(0xFF000000);

  // 상태 — 이 4쌍만 상태를 말한다
  static const amber500 = Color(0xFFF59E0B); // 사람 대기
  static const amber100 = Color(0xFFFEF3C7);
  static const red500 = Color(0xFFFF4E51); // 실패 · 중단
  static const red100 = Color(0xFFFFE1E1);
  static const red50 = Color(0xFFFFEFEF);
  static const green700 = Color(0xFF15803D); // 완료
  static const green500 = Color(0xFF22C55E);
  static const green100 = Color(0xFFDCFCE7);
  static const green50 = Color(0xFFF0FDF4);

  static const white = Color(0xFFFFFFFF);
}

/// 상태 배지 색 쌍
enum MediStatusTone {
  /// 사람 대기 — 승인 대기, 수락 대기, 보완 필요
  waiting(MediColors.amber500, MediColors.amber100, MediColors.amber500),

  /// 진행 중 — 실행 중, 승인됨
  active(MediColors.brand500, MediColors.brand50, MediColors.brand500),

  /// 완료
  done(MediColors.green700, MediColors.green100, MediColors.green500),

  /// 중립 — 거절됨, 만료됨, 대기, 낮음
  neutral(MediColors.gray600, MediColors.gray100, MediColors.gray400),

  /// 실패 · 중단 · 심각
  danger(MediColors.red500, MediColors.red50, MediColors.red500);

  const MediStatusTone(this.fg, this.bg, this.dot);
  final Color fg;
  final Color bg;
  final Color dot;
}

// ─────────────────────────────────────────────────────────────
// Typography
// ─────────────────────────────────────────────────────────────

abstract final class MediFonts {
  static const sans = 'Pretendard';
  static const mono = 'JetBrainsMono';
}

/// 웹(11~13px)보다 한 단계 큰 모바일 스케일.
abstract final class MediType {
  static const screenTitle = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: MediColors.gray800,
  );

  static const greeting = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.38,
    color: MediColors.gray800,
  );

  /// md h1
  static const docTitle = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.52,
    color: MediColors.gray800,
  );

  /// md h2
  static const sectionHeading = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.19,
    color: MediColors.gray800,
  );

  /// 카드 제목 (상세 화면 최상단)
  static const cardTitleLg = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: MediColors.gray800,
  );

  /// 카드 제목 (목록)
  static const cardTitle = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: MediColors.gray800,
  );

  /// md 본문
  static const docBody = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 16,
    height: 1.75,
    color: MediColors.gray800,
  );

  /// 리스트 항목 제목
  static const listTitle = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: MediColors.gray800,
  );

  /// 카드 본문
  static const body = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 13.5,
    height: 1.55,
    color: MediColors.gray700,
  );

  /// 보조 설명
  static const caption = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 12.5,
    height: 1.5,
    color: MediColors.gray500,
  );

  /// 배지 텍스트
  static const badge = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
  );

  /// 필드 라벨 (uppercase)
  static const fieldLabel = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.44,
    color: MediColors.gray500,
  );

  /// 섹션 라벨 (mono, uppercase)
  static const sectionLabel = TextStyle(
    fontFamily: MediFonts.mono,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.63,
    color: MediColors.gray500,
  );

  /// 타임스탬프
  static const timestamp = TextStyle(
    fontFamily: MediFonts.mono,
    fontSize: 11,
    color: MediColors.gray400,
  );

  /// 인라인 코드 · 식별자
  static const code = TextStyle(
    fontFamily: MediFonts.mono,
    fontSize: 12.5,
    height: 1.7,
    color: MediColors.gray800,
  );

  static const tabLabel = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: MediColors.gray500,
  );

  static const tabLabelActive = TextStyle(
    fontFamily: MediFonts.sans,
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    color: MediColors.brand500,
  );
}

// ─────────────────────────────────────────────────────────────
// Spacing · Radius · Sizing
// ─────────────────────────────────────────────────────────────

abstract final class MediSpace {
  /// 화면 좌우 패딩
  static const screenH = 18.0;

  /// 콘텐츠 영역 상하 패딩
  static const contentV = 15.0;

  /// 카드 내부 패딩
  static const cardPad = EdgeInsets.symmetric(horizontal: 14, vertical: 13);

  /// 카드 사이
  static const cardGap = 10.0;

  /// 섹션 사이
  static const sectionGap = 20.0;

  /// 배지 패딩
  static const badgePad = EdgeInsets.symmetric(horizontal: 8, vertical: 3);
}

abstract final class MediRadius {
  static const monoBadge = 4.0;
  static const icon = 7.0;
  static const docBlock = 8.0;
  static const listRow = 10.0;
  static const card = 11.0;
  static const cardLg = 12.0;
  static const input = 13.0;
  static const sheet = 20.0;

  /// pill = height / 2
  static double pill(double height) => height / 2;
}

abstract final class MediSize {
  /// 액션바 버튼 높이 — 터치 타깃 하한
  static const actionButton = 48.0;

  /// 리스트 행 전이 버튼
  static const rowButton = 36.0;

  /// 필터 칩
  static const chip = 28.0;

  /// 세그먼트 알약
  static const segment = 34.0;

  /// 하단 탭 아이콘
  static const tabIcon = 22.0;

  /// 카드 좌측 심각도 바
  static const severityBar = 4.0;

  /// 리스트 행 좌측 상태 바
  static const statusBar = 3.0;
}

abstract final class MediShadow {
  /// 세그먼트 활성 알약
  static const segment = [
    BoxShadow(color: Color(0x12000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// 바텀시트
  static const sheet = [
    BoxShadow(color: Color(0x29000000), blurRadius: 24, offset: Offset(0, -6)),
  ];

  static const scrim = Color(0x6B000000); // rgba(0,0,0,.42)
}

/// 기본 카드 테두리
final mediCardBorder = Border.all(color: MediColors.gray200, width: 1);
