class MarkingCriterion {
  const MarkingCriterion({
    required this.key,
    required this.label,
    required this.max,
  });
  final String key;
  final String label;
  final int max;
}

const List<MarkingCriterion> kMarkingCriteria = [
  MarkingCriterion(key: 'c1', label: 'Interface/Structure Design', max: 10),
  MarkingCriterion(key: 'c2', label: 'Reasonable Function', max: 10),
  MarkingCriterion(key: 'c3', label: 'Properly Working (no errors)', max: 10),
  MarkingCriterion(key: 'c4', label: 'Usability', max: 10),
  MarkingCriterion(key: 'c5', label: 'Creative Idea', max: 10),
];

const int kTotalMaxMarks = 50;
