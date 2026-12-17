import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../engines/economy_manager.dart';
import '../models/real_estate_models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

enum _PropertyFilter { all, owned, residential, commercial, tourism, mega }

class RealEstateSheet extends StatefulWidget {
  final bool embedded;

  const RealEstateSheet({super.key, this.embedded = false});

  @override
  State<RealEstateSheet> createState() => _RealEstateSheetState();
}

class _RealEstateSheetState extends State<RealEstateSheet> {
  _PropertyFilter _filter = _PropertyFilter.all;

  List<RealEstateProperty> _filtered(RealEstateState state) {
    return switch (_filter) {
      _PropertyFilter.all => state.properties,
      _PropertyFilter.owned =>
        state.properties.where((p) => p.isOwned).toList(),
      _PropertyFilter.residential => state.properties
          .where((p) => p.category == PropertyCategory.residential)
          .toList(),
      _PropertyFilter.commercial => state.properties
          .where((p) => p.category == PropertyCategory.commercial)
          .toList(),
      _PropertyFilter.tourism => state.properties
          .where((p) => p.category == PropertyCategory.tourism)
          .toList(),
      _PropertyFilter.mega => state.properties
          .where((p) => p.category == PropertyCategory.mega)
          .toList(),
    };
  }

  void _showFeedback(BuildContext context, String message, bool isSuccess) {
    final app = context.appColors;
    final cs = context.colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isSuccess ? app.positive : cs.error,
          content: Text(
            message,
            style: TextStyle(
              color: isSuccess ? Colors.white : cs.onError,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final re = manager.realEstateState;
        final discount = manager.realEstateConstructionDiscount;
        final rentMult = manager.realEstateRentBonusMultiplier;
        final items = _filtered(re);
        final horizontalPad = widget.embedded ? 0.0 : 18.0;

        final summaryStrip = Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: Row(
            children: [
              _statPill(
                context,
                'PORTFÖY',
                Formatters.formatShort(manager.totalRealEstateValue),
                cs.onSurface,
              ),
              const SizedBox(width: 8),
              _statPill(
                context,
                'KİRA / SAAT',
                Formatters.formatShort(manager.totalRealEstateHourlyRent),
                app.positive,
              ),
              const SizedBox(width: 8),
              _statPill(
                context,
                'DOLULUK',
                '%${(re.averageOccupancy * 100).round()}',
                app.info,
              ),
            ],
          ),
        );

        final filterBar = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: Row(
            children: [
              _filterChip(context, _PropertyFilter.all,
                  'Tümü (${re.properties.length})'),
              _filterChip(context, _PropertyFilter.owned,
                  'Mülklerim (${re.ownedPropertyTypeCount})'),
              _filterChip(context, _PropertyFilter.residential, 'Konut'),
              _filterChip(context, _PropertyFilter.commercial, 'Ticari'),
              _filterChip(context, _PropertyFilter.tourism, 'Turizm'),
              _filterChip(context, _PropertyFilter.mega, 'Mega'),
            ],
          ),
        );

        Widget buildCard(RealEstateProperty prop) => _PropertyCard(
              property: prop,
              playerCash: manager.playerCash,
              discountRate: discount,
              rentBonusMultiplier: rentMult,
              onTapDetail: () => _openPropertyDetailModal(context, prop.id),
              onQuickBuy: () {
                final res = manager.buyRealEstate(prop.id);
                _showFeedback(context, res.message, res.success);
              },
            );

        if (widget.embedded) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (discount > 0) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: app.positive.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'İnşaat İndirimi: -%${(discount * 100).round()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: app.positive,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              summaryStrip,
              const SizedBox(height: 10),
              filterBar,
              const SizedBox(height: 10),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Bu filtrede henüz mülk bulunmuyor.',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...items.map(
                  (prop) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: buildCard(prop),
                  ),
                ),
            ],
          );
        }

        return Column(
          children: [
            // Başlık
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: app.warning.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.real_estate_agent_rounded,
                      color: app.warning,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gayrimenkul Portföyü',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          'Kira Geliri • Tadilat • Ekspertiz Al-Sat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (discount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: app.positive.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '-%${(discount * 100).round()} İnşaat',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: app.positive,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 3'lü Özet Hap Şeridi
            summaryStrip,

            const SizedBox(height: 10),

            // Kategori Filtre Çipleri
            filterBar,

            const SizedBox(height: 10),

            // Mülk Listesi
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Bu filtrede henüz mülk bulunmuyor.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 2, 18, 48),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => buildCard(items[index]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _statPill(
      BuildContext context, String label, String value, Color valueColor) {
    final cs = context.colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: AppTheme.surfaceCard(context, radius: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(
      BuildContext context, _PropertyFilter value, String label) {
    final cs = context.colorScheme;
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: selected,
        label: Text(label),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        ),
        visualDensity: VisualDensity.compact,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  void _openPropertyDetailModal(BuildContext context, String propertyId) {
    final cs = context.colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surfaceContainerLow,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.95,
        child: _PropertyDetailSheet(
          propertyId: propertyId,
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  final RealEstateProperty property;
  final double playerCash;
  final double discountRate;
  final double rentBonusMultiplier;
  final VoidCallback onTapDetail;
  final VoidCallback onQuickBuy;

  const _PropertyCard({
    required this.property,
    required this.playerCash,
    required this.discountRate,
    required this.rentBonusMultiplier,
    required this.onTapDetail,
    required this.onQuickBuy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    final buyPrice = property.effectiveBuyPrice(discountRate: discountRate);
    final canAfford = property.canBuyMore && playerCash >= buyPrice;
    final deltaPct = property.valueChangePercent;
    final isUp = deltaPct >= 0;
    final effectiveRent = property.hourlyRent * rentBonusMultiplier;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTapDetail,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: AppTheme.surfaceCard(
          context,
          radius: 16,
          borderColor: property.isOwned
              ? app.positive.withValues(alpha: 0.35)
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 16:9 kompakt mimari görsel
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    property.imageAsset,
                    width: 112,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 112,
                      height: 68,
                      color: cs.surfaceContainerHighest,
                      child: Icon(property.category.icon,
                          color: cs.onSurfaceVariant),
                    ),
                  ),
                ),
                Positioned(
                  left: 5,
                  top: 5,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${property.ownedUnits}/${property.maxUnits}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),

            // Mülk Bilgisi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          property.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (isUp ? app.positive : cs.error)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${isUp ? '+' : ''}%${deltaPct.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isUp ? app.positive : cs.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    property.isOwned
                        ? 'Kira: ${Formatters.formatShort(effectiveRent)}/sa • ${property.renovationLabel}'
                        : 'Getiri: ${Formatters.formatShort(property.baseHourlyRent * rentBonusMultiplier)}/sa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          property.isOwned ? FontWeight.w600 : FontWeight.normal,
                      color: property.isOwned
                          ? app.positive
                          : cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Formatters.formatShort(buyPrice),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: property.isOwned
                            ? onTapDetail
                            : (canAfford ? onQuickBuy : null),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            property.isOwned
                                ? 'Yönet'
                                : (property.canBuyMore ? 'Satın Al' : 'Dolu'),
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyDetailSheet extends StatefulWidget {
  final String propertyId;

  const _PropertyDetailSheet({
    required this.propertyId,
  });

  @override
  State<_PropertyDetailSheet> createState() => _PropertyDetailSheetState();
}

class _PropertyDetailSheetState extends State<_PropertyDetailSheet> {
  String? _statusMessage;
  bool _statusPositive = true;

  void _setFeedback(String message, bool isSuccess) {
    setState(() {
      _statusMessage = message;
      _statusPositive = isSuccess;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final app = context.appColors;

    return Consumer<EconomyManager>(
      builder: (context, manager, _) {
        final prop = manager.realEstateState.findById(widget.propertyId);
        if (prop == null) return const SizedBox.shrink();

        final discount = manager.realEstateConstructionDiscount;
        final rentMult = manager.realEstateRentBonusMultiplier;
        final buyPrice = prop.effectiveBuyPrice(discountRate: discount);
        final renoCost = prop.renovationCost(discountRate: discount);
        final canBuy = prop.canBuyMore && manager.playerCash >= buyPrice;
        final canRenovate = prop.canRenovate && manager.playerCash >= renoCost;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 16:9 Büyük Mimari Render
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        prop.imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, err, ___) => Container(
                          color: cs.surfaceContainerHighest,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                prop.category.icon,
                                size: 42,
                                color: cs.onSurfaceVariant,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Görsel yüklenemedi: ${prop.imageAsset}\n$err',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.68),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${prop.category.title} • ${prop.ownedUnits}/${prop.maxUnits} Adet',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                prop.name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                prop.subtitle,
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 14),

              // Özet Finans Kartı
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  children: [
                    _kvRow(
                      context,
                      'Birim Ekspertiz Değeri',
                      Formatters.formatShort(prop.unitAppraisalValue),
                      cs.onSurface,
                    ),
                    const SizedBox(height: 8),
                    _kvRow(
                      context,
                      'Saatlik Net Kira',
                      prop.isOwned
                          ? '${Formatters.formatShort(prop.hourlyRent * rentMult)}/sa'
                          : '${Formatters.formatShort(prop.baseHourlyRent * rentMult)}/sa (tahmini)',
                      app.positive,
                    ),
                    const SizedBox(height: 8),
                    _kvRow(
                      context,
                      'Doluluk & Toplam Tahsilat',
                      '%${(prop.occupancyRate * 100).round()} • ${Formatters.formatShort(prop.totalRentCollected)}',
                      app.info,
                    ),
                    if (discount > 0) ...[
                      const SizedBox(height: 8),
                      _kvRow(
                        context,
                        'İnşaat Holding İndirimi',
                        '-%${(discount * 100).round()}',
                        app.positive,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 12),

              if (_statusMessage != null) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: (_statusPositive ? app.positive : cs.error)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: (_statusPositive ? app.positive : cs.error)
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusPositive ? app.positive : cs.error,
                    ),
                  ),
                ),
              ],

              // Satın Al / Sat Aksiyonları (Üst Konum)
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: canBuy
                          ? () {
                              final res = manager.buyRealEstate(prop.id);
                              _setFeedback(res.message, res.success);
                            }
                          : null,
                      icon: const Icon(Icons.add_business_rounded, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          prop.canBuyMore
                              ? 'Satın Al (${Formatters.formatShort(buyPrice)})'
                              : 'Maks. Adet',
                        ),
                      ),
                    ),
                  ),
                  if (prop.isOwned) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final res = manager.sellRealEstate(prop.id);
                          _setFeedback(res.message, res.success);
                        },
                        icon: const Icon(Icons.sell_rounded, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '1 Sat (${Formatters.formatShort(prop.unitAppraisalValue)})',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Kiracı Stratejisi
              Text(
                'KİRACI STRATEJİSİ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...TenantStrategy.values.map((strategy) {
                final selected = prop.tenantStrategy == strategy;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () =>
                        manager.setRealEstateTenantStrategy(prop.id, strategy),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: AppTheme.surfaceCard(
                        context,
                        radius: 14,
                        borderColor: selected ? cs.primary : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected ? cs.primary : cs.onSurfaceVariant,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strategy.title,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                ),
                                Text(
                                  strategy.subtitle,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              // Tadilat & Modernizasyon
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.surfaceCard(context, radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tadilat: ${prop.renovationLabel}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        Text(
                          'Seviye ${prop.renovationLevel}/${RealEstateProperty.maxRenovationLevel}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: app.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: prop.renovationLevel /
                            RealEstateProperty.maxRenovationLevel,
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      prop.canRenovate
                          ? 'Sonraki: ${prop.nextRenovationLabel} (+%25 kira, +%16 değer)'
                          : 'Bu mülk maksimum lüks ve verimlilik seviyesinde.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (prop.isOwned && prop.canRenovate) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: canRenovate
                              ? () {
                                  final res =
                                      manager.renovateRealEstate(prop.id);
                                  _setFeedback(res.message, res.success);
                                }
                              : null,
                          icon: const Icon(Icons.handyman_rounded, size: 18),
                          label: Text(
                            'Tadilat Yap (${Formatters.formatShort(renoCost)})',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _kvRow(
      BuildContext context, String label, String value, Color valueColor) {
    final cs = context.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
