import 'package:flutter/widgets.dart';

/// A responsive and scrollable grid layout that arranges its children
/// into multiple rows with a fixed number of items per row.
///
/// The layout automatically adapts to the available width by computing
/// how many items can fit per row without exceeding [maxItemsPerRow].
///
/// Useful for dashboard-like UIs or item galleries.
class FlexGridLayout extends StatelessWidget {
  /// The list of widgets to display in the grid.
  final List<Widget> children;

  /// The horizontal spacing between items in the same row.
  final double spacing;

  /// The vertical spacing between rows.
  final double runSpacing;

  /// The maximum number of items allowed per row.
  ///
  /// The actual number may be less depending on the available width
  /// and the [minItemWidth].
  final int maxItemsPerRow;

  /// The minimum width required for each item.
  ///
  /// This value is used to calculate how many items can fit per row.
  final double minItemWidth;

  /// The minimum height for each item. If null, the item’s height will
  /// depend on its child's intrinsic height.
  final double? minItemHeight;

  /// Creates a responsive grid layout with custom spacing and sizing constraints.
  const FlexGridLayout({
    super.key,
    required this.children,
    this.spacing = 8,
    this.runSpacing = 8,
    this.maxItemsPerRow = 3,
    this.minItemWidth = 470,
    this.minItemHeight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      /// Measures the available width to dynamically calculate layout.
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth;
        final int itemCount = children.length;

        // Determine how many items can fit per row, respecting spacing and maxItemsPerRow
        int itemsPerRow = (availableWidth / (minItemWidth + spacing))
            .floor()
            .clamp(1, maxItemsPerRow);

        // Determine the number of required rows
        int rows = (itemCount / itemsPerRow).ceil();

        // Calculate the actual width of each item
        double itemWidth =
            (availableWidth - (spacing * (itemsPerRow - 1))) / itemsPerRow;

        return SingleChildScrollView(
          child: Column(
            children: List.generate(rows, (rowIndex) {
              // Calculate the index range for the current row
              int startIndex = rowIndex * itemsPerRow;
              int endIndex = (startIndex + itemsPerRow).clamp(0, itemCount);

              return Padding(
                // Add vertical spacing except after the last row
                padding: EdgeInsets.only(
                  bottom: rowIndex < rows - 1 ? runSpacing : 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: children
                      .sublist(startIndex, endIndex)
                      .asMap()
                      .entries
                      .map(
                        (entry) => Padding(
                          // Add horizontal spacing except after the last item
                          padding: EdgeInsets.only(
                            right: entry.key < endIndex - startIndex - 1
                                ? spacing
                                : 0,
                          ),
                          child: SizedBox(
                            width: itemWidth,
                            height: minItemHeight,
                            child: entry.value,
                          ),
                        ),
                      )
                      .toList(),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
