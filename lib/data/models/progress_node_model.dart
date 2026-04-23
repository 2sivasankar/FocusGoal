class ProgressNode {
  String title;
  double progress;
  bool expanded;
  List<ProgressNode> children;

  ProgressNode({
    required this.title,
    this.progress = 0.0,
    this.expanded = false,
    List<ProgressNode>? children,
  }) : children = children ?? [];

  bool get isLeaf => children.isEmpty;
  bool get isCompleted => progress == 1.0;
}
