import 'package:ultimate_metronome_pro/design_system/drawables/app_drawables.dart';

enum MusicalNotesEnum {
  // Legacy (kept for compatibility)
  wholeNote,
  halfNote,
  quarterNote,
  eighthNote,
  sixteenthNote,
  thirtySecondNote,
  tripletNote,
  tripletRestNote,

  // Subdivision icons
  noteQuarter,
  noteEighthPair,
  noteEighthRestEighth,
  noteTripletEighth,
  noteTripletRestEighthEighth,
  noteTripletEighthRestEighth,
  noteTripletEighthEighthRest,
  noteTripletRestEighthRest,
  noteSixteenthGroup,
  noteSixteenthRestSixteenthRestEighth,
  noteTwoSixteenthEighth,
  noteEighthTwoSixteenth,
  noteDottedEighthSixteenth,
  noteSixteenthDottedEighth,
  noteSixteenthEighthSixteenth,
}

String musicalNoteIconString(MusicalNotesEnum type) {
  switch (type) {
    case MusicalNotesEnum.wholeNote:
    case MusicalNotesEnum.halfNote:
    case MusicalNotesEnum.thirtySecondNote:
      return '';
    case MusicalNotesEnum.quarterNote:
      return AppDrawables.quarterIcon;
    case MusicalNotesEnum.eighthNote:
      return AppDrawables.eighthIcon;
    case MusicalNotesEnum.sixteenthNote:
      return AppDrawables.sixteenthIcon;
    case MusicalNotesEnum.tripletNote:
      return AppDrawables.tripletIcon;
    case MusicalNotesEnum.tripletRestNote:
      return AppDrawables.tripletRestIcon;
    case MusicalNotesEnum.noteQuarter:
      return AppDrawables.noteQuarter;
    case MusicalNotesEnum.noteEighthPair:
      return AppDrawables.noteEighthPair;
    case MusicalNotesEnum.noteEighthRestEighth:
      return AppDrawables.noteEighthRestEighth;
    case MusicalNotesEnum.noteTripletEighth:
      return AppDrawables.noteTripletEighth;
    case MusicalNotesEnum.noteTripletRestEighthEighth:
      return AppDrawables.noteTripletRestEighthEighth;
    case MusicalNotesEnum.noteTripletEighthRestEighth:
      return AppDrawables.noteTripletEighthRestEighth;
    case MusicalNotesEnum.noteTripletEighthEighthRest:
      return AppDrawables.noteTripletEighthEighthRest;
    case MusicalNotesEnum.noteTripletRestEighthRest:
      return AppDrawables.noteTripletRestEighthRest;
    case MusicalNotesEnum.noteSixteenthGroup:
      return AppDrawables.noteSixteenthGroup;
    case MusicalNotesEnum.noteSixteenthRestSixteenthRestEighth:
      return AppDrawables.noteSixteenthRestSixteenthRestEighth;
    case MusicalNotesEnum.noteTwoSixteenthEighth:
      return AppDrawables.noteTwoSixteenthEighth;
    case MusicalNotesEnum.noteEighthTwoSixteenth:
      return AppDrawables.noteEighthTwoSixteenth;
    case MusicalNotesEnum.noteDottedEighthSixteenth:
      return AppDrawables.noteDottedEighthSixteenth;
    case MusicalNotesEnum.noteSixteenthDottedEighth:
      return AppDrawables.noteSixteenthDottedEighth;
    case MusicalNotesEnum.noteSixteenthEighthSixteenth:
      return AppDrawables.noteSixteenthEighthSixteenth;
  }
}

/// Ordered list of all 15 subdivision icons, matching kAppSubdivisionMusicalSignature indices.
const List<MusicalNotesEnum> kSubdivisionNoteIcons = [
  MusicalNotesEnum.noteQuarter,
  MusicalNotesEnum.noteEighthPair,
  MusicalNotesEnum.noteEighthRestEighth,
  MusicalNotesEnum.noteTripletEighth,
  MusicalNotesEnum.noteTripletRestEighthEighth,
  MusicalNotesEnum.noteTripletEighthRestEighth,
  MusicalNotesEnum.noteTripletEighthEighthRest,
  MusicalNotesEnum.noteTripletRestEighthRest,
  MusicalNotesEnum.noteSixteenthGroup,
  MusicalNotesEnum.noteSixteenthRestSixteenthRestEighth,
  MusicalNotesEnum.noteTwoSixteenthEighth,
  MusicalNotesEnum.noteEighthTwoSixteenth,
  MusicalNotesEnum.noteDottedEighthSixteenth,
  MusicalNotesEnum.noteSixteenthDottedEighth,
  MusicalNotesEnum.noteSixteenthEighthSixteenth,
];
