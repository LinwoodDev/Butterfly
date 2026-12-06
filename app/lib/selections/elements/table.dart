part of '../selection.dart';

class TableElementSelection extends ElementSelection<TableElement> {
  final TableHitTarget? target;
  final TableCellTarget? rangeEnd;

  TableElementSelection(super.selected, {this.target, this.rangeEnd});

  @override
  List<Widget> buildProperties(BuildContext context) {
    final element = selected.first.element;
    final target = this.target;
    if (target != null) {
      return _buildTargetProperties(context, element, target);
    }
    return [
      ...super.buildProperties(context),
      _TableCountTile(
        title: AppLocalizations.of(context).rows,
        value: element.rows,
        onChanged: (value) => updateElements(
          context,
          elements.map((e) => _resizeTable(e, rows: value)).toList(),
        ),
      ),
      _TableCountTile(
        title: AppLocalizations.of(context).columns,
        value: element.columns,
        onChanged: (value) => updateElements(
          context,
          elements.map((e) => _resizeTable(e, columns: value)).toList(),
        ),
      ),
      _TableBorderControls(
        value: element.border,
        title: AppLocalizations.of(context).border,
        onChanged: (change) => updateElements(
          context,
          elements.map((e) => e.copyWith(border: change(e.border))).toList(),
        ),
      ),
      _TableColorControls(
        value: element.fillColor,
        title: AppLocalizations.of(context).fill,
        onChanged: (change) => updateElements(
          context,
          elements
              .map((e) => e.copyWith(fillColor: change(e.fillColor)))
              .toList(),
        ),
      ),
    ];
  }

  List<Widget> _buildTargetProperties(
    BuildContext context,
    TableElement element,
    TableHitTarget target,
  ) => switch (target) {
    TableCellTarget(:final row, :final column) => _buildCellProperties(
      context,
      element,
      row,
      column,
    ),
    TableLineTarget(:final axis, :final line) => [
      _TableBorderControls(
        value: element.borderAt(axis, line, 0),
        title: axis == .horizontal
            ? AppLocalizations.of(context).horizontalBorder
            : AppLocalizations.of(context).verticalBorder,
        onChanged: (change) {
          var updated = elements.first;
          for (
            var segment = 0;
            segment < updated.borderSegmentCount(axis);
            segment++
          ) {
            updated = updated.setBorder(
              axis,
              line,
              segment,
              change(updated.borderAt(axis, line, segment)),
            );
          }
          updateElements(context, [updated]);
        },
      ),
    ],
    TableBorderTarget(:final axis, :final line, :final segment) => [
      _TableBorderControls(
        value: element.borderAt(axis, line, segment),
        title: AppLocalizations.of(context).cellBorder,
        onChanged: (change) {
          final current = elements.first;
          updateElements(context, [
            current.setBorder(
              axis,
              line,
              segment,
              change(current.borderAt(axis, line, segment)),
            ),
          ]);
        },
      ),
    ],
  };

  List<Widget> _buildCellProperties(
    BuildContext context,
    TableElement element,
    int row,
    int column,
  ) {
    final renderer = TableRenderer(element);
    final bounds = renderer.cellRect(row, column);
    final cells = tableCellRange(
      TableCellTarget(row, column),
      rangeEnd,
    ).toList();
    TableElement updateCells(
      TableElement Function(TableElement, TableCellTarget) update,
    ) {
      var updated = elements.first;
      for (final cell in cells) {
        updated = update(updated, cell);
      }
      return updated;
    }

    return [
      ExactSlider(
        header: Text(AppLocalizations.of(context).rowHeight),
        value: bounds.height,
        min: 10,
        max: 1000,
        sliderStep: 1,
        defaultValue: 60,
        onChangeEnd: (height) {
          var updated = elements.first;
          for (final row in cells.map((cell) => cell.row).toSet()) {
            updated = updated.setRowExtent(row, height);
          }
          updateElements(context, [updated]);
        },
      ),
      ExactSlider(
        header: Text(AppLocalizations.of(context).columnWidth),
        value: bounds.width,
        min: 10,
        max: 1000,
        sliderStep: 1,
        defaultValue: 120,
        onChangeEnd: (width) {
          var updated = elements.first;
          for (final column in cells.map((cell) => cell.column).toSet()) {
            updated = updated.setColumnExtent(column, width);
          }
          updateElements(context, [updated]);
        },
      ),
      _TableColorControls(
        value: element.cellAt(row, column).fillColor,
        title: AppLocalizations.of(context).cellColor,
        onChanged: (change) => updateElements(context, [
          updateCells(
            (element, cell) => element.setCell(
              cell.row,
              cell.column,
              element
                  .cellAt(cell.row, cell.column)
                  .copyWith(
                    fillColor: change(
                      element.cellAt(cell.row, cell.column).fillColor,
                    ),
                  ),
            ),
          ),
        ]),
      ),
      _TableBorderControls(
        value: element.borderAt(TableAxis.horizontal, row, column),
        title: AppLocalizations.of(context).cellBorders,
        onChanged: (change) => updateElements(context, [
          updateCells(
            (element, cell) =>
                element.updateCellBorders(cell.row, cell.column, change),
          ),
        ]),
      ),
    ];
  }

  TableElement _resizeTable(TableElement element, {int? rows, int? columns}) {
    final nextRows = rows ?? element.rows;
    final nextColumns = columns ?? element.columns;
    var updated = element;
    while (updated.rows < nextRows) {
      updated = updated.insertRow(updated.rows);
    }
    while (updated.rows > nextRows) {
      updated = updated.removeRow(updated.rows - 1);
    }
    while (updated.columns < nextColumns) {
      updated = updated.insertColumn(updated.columns);
    }
    while (updated.columns > nextColumns) {
      updated = updated.removeColumn(updated.columns - 1);
    }
    return updated;
  }

  @override
  Selection insert(dynamic element) {
    if (element is Renderer<TableElement>) {
      return TableElementSelection(
        [...selected, element],
        target: target,
        rangeEnd: rangeEnd,
      );
    }
    return super.insert(element);
  }

  @override
  Selection? replaceSelected(List<Renderer<TableElement>>? selected) {
    if (selected == null || selected.isEmpty) return null;
    return TableElementSelection(selected, target: target, rangeEnd: rangeEnd);
  }

  @override
  PhosphorIconData icon({bool filled = false}) =>
      filled ? PhosphorIconsFill.table : PhosphorIconsLight.table;

  @override
  String getLocalizedName(BuildContext context) =>
      AppLocalizations.of(context).table;
}
