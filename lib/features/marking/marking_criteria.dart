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
  MarkingCriterion(key: 'c1', label: 'Problem Identification & Relevance', max: 10),
  MarkingCriterion(key: 'c2', label: 'Innovation & Creativity', max: 10),
  MarkingCriterion(key: 'c3', label: 'Technical Implementation', max: 25),
  MarkingCriterion(key: 'c4', label: 'Functionality & Performance', max: 15),
  MarkingCriterion(key: 'c5', label: 'Design & User Experience', max: 10),
  MarkingCriterion(key: 'c6', label: 'Practical Application & Impact', max: 10),
  MarkingCriterion(key: 'c7', label: 'Presentation & Demonstration', max: 10),
  MarkingCriterion(key: 'c8', label: 'Technical Knowledge & Q&A', max: 10),
];

const int kTotalMaxMarks = 100;
