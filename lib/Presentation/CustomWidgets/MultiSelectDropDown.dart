import 'package:flutter/material.dart';

class PopupMultiSelectDropdown<T> extends StatefulWidget {
  final List<T> items;
  final Set<T> selectedItems;
  final String Function(T) getLabel;
  final void Function(Set<T>) onChanged;
  final String hint;
  final double width;

  const PopupMultiSelectDropdown({
    super.key,
    required this.items,
    required this.selectedItems,
    required this.getLabel,
    required this.onChanged,
    this.hint = "Select items",
    this.width = 300,
  });

  @override
  State<PopupMultiSelectDropdown<T>> createState() => _PopupMultiSelectDropdownState<T>();
}

class _PopupMultiSelectDropdownState<T> extends State<PopupMultiSelectDropdown<T>> {
  final LayerLink _layerLink = LayerLink();
  late TextEditingController _searchController;
  late ValueNotifier<Set<T>> _selectedNotifier;
  late ValueNotifier<List<T>> _filteredNotifier;
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedNotifier = ValueNotifier(Set<T>.from(widget.selectedItems));
    _filteredNotifier = ValueNotifier(widget.items);
  }

  void _toggleDropdown() {
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlay();
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      _removeDropdown();
    }
  }

  void _removeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlay() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Offset position = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _removeDropdown,
        child: Stack(
          children: [
            Positioned(
              left: position.dx,
              top: position.dy + renderBox.size.height,
              width: widget.width,
              child: CompositedTransformFollower(
                offset: const Offset(0, 0),
                link: _layerLink,
                showWhenUnlinked: false,
                child: Material(
                  elevation: 4,
                  color: const Color(0xFF0C0C1E),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Search...",
                            hintStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: const Color(0xFF1B1B2F),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          ),
                          onChanged: (value) {
                            _filteredNotifier.value = widget.items
                                .where((item) => widget.getLabel(item).toLowerCase().contains(value.toLowerCase()))
                                .toList();
                          },
                        ),
                      ),
                      const Divider(color: Colors.white24, height: 1),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 250),
                        child: ValueListenableBuilder<List<T>>(
                          valueListenable: _filteredNotifier,
                          builder: (_, filteredItems, __) {
                            return ValueListenableBuilder<Set<T>>(
                              valueListenable: _selectedNotifier,
                              builder: (_, selectedItems, __) {
                                return ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: filteredItems.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
                                  itemBuilder: (_, index) {
                                    final item = filteredItems[index];
                                    final isSelected = selectedItems.contains(item);
                                    return ListTile(
                                      title: Text(widget.getLabel(item), style: const TextStyle(color: Colors.white)),
                                      trailing: isSelected ? const Icon(Icons.check, color: Colors.blueAccent) : null,
                                      onTap: () {
                                        final updated = Set<T>.from(selectedItems);
                                        if (isSelected) {
                                          updated.remove(item);
                                        } else {
                                          updated.add(item);
                                        }
                                        _selectedNotifier.value = updated;
                                        widget.onChanged(updated);
                                      },
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: ValueListenableBuilder<Set<T>>(
        valueListenable: _selectedNotifier,
        builder: (_, selected, __) {
          return GestureDetector(
            onTap: _toggleDropdown,
            child: Container(
              width: widget.width,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white30),
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF1B1B2F),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selected.isEmpty
                          ? widget.hint
                          : selected.map(widget.getLabel).join(', '),
                      style: TextStyle(
                        color: selected.isEmpty ? Colors.white60 : Colors.white,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _removeDropdown();
    _searchController.dispose();
    _selectedNotifier.dispose();
    _filteredNotifier.dispose();
    super.dispose();
  }
}