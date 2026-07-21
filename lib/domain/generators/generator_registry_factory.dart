import 'chapter2_generators.dart';
import 'chapter3_generators.dart';
import 'chapter4_generators.dart';
import 'chapter5_generators.dart';
import 'chapter6_generators.dart';
import 'chapter7_generators.dart';
import 'chapter8_generators.dart';
import 'chapter9_generators.dart';
import 'chapter10_generators.dart';
import 'chapter11_generators.dart';
import 'chapter12_generators.dart';
import 'chapter13_generators.dart';
import 'chapter14_generators.dart';
import 'compare_numbers_generator.dart';
import 'expanded_form_generator.dart';
import 'face_value_generator.dart';
import 'guardian_generator.dart';
import 'number_sequence_generator.dart';
import 'number_words_generator.dart';
import 'ordering_generator.dart';
import 'place_value_generator.dart';
import 'predecessor_successor_generator.dart';
import 'question_generator.dart';

/// All generators available in this build.
/// Chapters 1-14 implemented.
GeneratorRegistry buildGeneratorRegistry() => GeneratorRegistry(const [
      // Chapter 1 — Number Valley
      PlaceValueGenerator(),
      CompareNumbersGenerator(),
      ExpandedFormGenerator(),
      NumberSequenceGenerator(),
      FaceValueGenerator(),
      OrderingGenerator(),
      PredecessorSuccessorGenerator(),
      NumberWordsGenerator(),
      GuardianGenerator(),
      // Chapter 2 — Sum Village
      AddVerticalGenerator(),
      AddCarryingGenerator(),
      SubVerticalGenerator(),
      SubBorrowingGenerator(),
      AddSubWordProblemGenerator(),
      Chapter2GuardianGenerator(),
      // Chapter 3 — Multiplication Forest
      MulFactsGenerator(),
      EqualGroupsGenerator(),
      ArraysGenerator(),
      MulMultiDigitGenerator(),
      MulWordProblemGenerator(),
      Chapter3GuardianGenerator(),
      // Chapter 4 — Division Harbour
      DivSharingGenerator(),
      DivGroupingGenerator(),
      DivRemainderGenerator(),
      DivLongGenerator(),
      DivWordProblemGenerator(),
      Chapter4GuardianGenerator(),
      // Chapter 5 — Operations Kingdom
      OpsSelectOperationGenerator(),
      OpsOneStepGenerator(),
      OpsMultiStepGenerator(),
      OpsReasonablenessGenerator(),
      Chapter5GuardianGenerator(),
      // Chapter 6 — Symbol Temple
      SymOperationsGenerator(),
      SymComparisonGenerator(),
      SymBracketsGenerator(),
      SymSentencesGenerator(),
      Chapter6GuardianGenerator(),
      // Chapter 7 — Factor Forge
      FacMultiplesGenerator(),
      FacFactorsGenerator(),
      FacFactorPairsGenerator(),
      FacCommonGenerator(),
      Chapter7GuardianGenerator(),
      // Chapter 8 — Fraction Islands
      FracEqualPartsGenerator(),
      FracRepresentGenerator(),
      FracCompareGenerator(),
      FracEquivalentGenerator(),
      FracAddSubGenerator(),
      Chapter8GuardianGenerator(),
      // Chapter 9 — Decimal Market
      DecNotationGenerator(),
      DecTenthsHundredthsGenerator(),
      DecCompareGenerator(),
      DecAddSubGenerator(),
      DecMoneyGenerator(),
      Chapter9GuardianGenerator(),
      // Chapter 10 — Measurement Workshop
      MeaLengthGenerator(),
      MeaMassGenerator(),
      MeaCapacityGenerator(),
      MeaConversionGenerator(),
      MeaWordProblemsGenerator(),
      Chapter10GuardianGenerator(),
      // Chapter 11 — Time City
      TimeReadClockGenerator(),
      TimeAmPmGenerator(),
      TimeDurationGenerator(),
      TimeCalendarGenerator(),
      TimeWordProblemsGenerator(),
      Chapter11GuardianGenerator(),
      // Chapter 12 — Data Garden
      DataCollectGenerator(),
      DataTallyGenerator(),
      DataTablesGenerator(),
      DataInterpretGenerator(),
      Chapter12GuardianGenerator(),
      // Chapter 13 — Angle Laboratory
      GeoLinesGenerator(),
      GeoRaysSegmentsGenerator(),
      GeoAngleIdentifyGenerator(),
      GeoAngleTypesGenerator(),
      Chapter13GuardianGenerator(),
      // Chapter 14 — Triangle Mountain
      TriIdentifyGenerator(),
      TriSidesVerticesGenerator(),
      TriClassifyGenerator(),
      TriConstructGenerator(),
      Chapter14GuardianGenerator(),
    ]);
