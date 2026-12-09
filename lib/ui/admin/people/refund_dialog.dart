import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/number_input.dart';
import '../../../domain/ledger.dart';
import '../../../domain/member.dart';
import '../../../domain/settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../shared_widgets/member_picker.dart';
import '../../shared_widgets/nb_button.dart';
import '../../shared_widgets/nb_text_field.dart';
import '../../theme/tokens.dart';

class RefundDialog extends StatefulWidget {
  const RefundDialog({
    super.key,
    required this.members,
    required this.categories,
    required this.catalogue,
    required this.onCreateMember,
    required this.onMemberCreated,
  });

  final List<Member> members;
  final List<String> categories;
  final List<AnytimeMeal> catalogue;
  final Future<Member> Function(MemberDraft) onCreateMember;
  final VoidCallback onMemberCreated;

  @override
  State<RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<RefundDialog> {
  late final List<Member> _members = [...widget.members];
  late Member _selected = _members.first;
  final _lunch = TextEditingController();
  final _breakfast = TextEditingController();
  final _brunch = TextEditingController();
  final _reason = TextEditingController();
  // One field per anytime meal this member holds, retired ones included
  // (ADR 0009): a retired meal's units are refunded, never stranded.
  var _anytime = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    _lunch.dispose();
    _breakfast.dispose();
    _brunch.dispose();
    _reason.dispose();
    for (final c in _anytime.values) {
      c.dispose();
    }
    super.dispose();
  }

  // A meal on grace is below zero: there is nothing of it to refund.
  void _prefill() {
    _lunch.text = '${max(0, _selected.balances.lunch)}';
    _breakfast.text = '${max(0, _selected.balances.breakfast)}';
    _brunch.text = '${max(0, _selected.balances.brunch)}';
    for (final c in _anytime.values) {
      c.dispose();
    }
    final orderedIds = [
      for (final m in groupMeals(widget.catalogue))
        if ((_selected.balances.anytime[m.id] ?? 0) > 0) m.id,
      for (final e in _selected.balances.anytime.entries)
        if (e.value > 0 && widget.catalogue.every((m) => m.id != e.key)) e.key,
    ];
    _anytime = {
      for (final id in orderedIds)
        id: TextEditingController(text: '${_selected.balances.anytime[id]}'),
    };
  }

  RefundDraft _draft() => RefundDraft(
        memberId: _selected.id,
        lunchUnits: parseWholeNumber(_lunch.text),
        breakfastUnits: parseWholeNumber(_breakfast.text),
        brunchUnits: parseWholeNumber(_brunch.text),
        anytimeUnits: {
          for (final e in _anytime.entries)
            e.key: parseWholeNumber(e.value.text),
        },
        reason: _reason.text.trim().isEmpty ? null : _reason.text.trim(),
        processedBy: '',
      );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.of(context);
    return AlertDialog(
      title: Text(text.refundsScreenDialogTitle, style: t.text.heading),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NbMemberField(
              label: text.refundsScreenMemberLabel,
              value: _selected,
              members: _members,
              onSelected: (m) => setState(() {
                if (_members.every((x) => x.id != m.id)) {
                  _members.add(m);
                  widget.onMemberCreated();
                }
                _selected = m;
                _prefill();
              }),
              onCreate: widget.onCreateMember,
              categories: widget.categories,
            ),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.refundsScreenLunchUnitsLabel,
              controller: _lunch,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.refundsScreenBreakfastUnitsLabel,
              controller: _breakfast,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.refundsScreenBrunchUnitsLabel,
              controller: _brunch,
              keyboardType: TextInputType.number,
            ),
            for (final e in _anytime.entries) ...[
              const SizedBox(height: NbSpace.sm),
              NbTextField(
                label: text.refundsScreenAnytimeUnitsLabel(
                  text.mealName(e.key, widget.catalogue),
                ),
                controller: e.value,
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.refundsScreenReasonLabel,
              controller: _reason,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(text.refundsScreenCancelButton),
        ),
        NbButton(
          label: text.refundsScreenProcessConfirmButton,
          onPressed: () => Navigator.pop(context, _draft()),
        ),
      ],
    );
  }
}
