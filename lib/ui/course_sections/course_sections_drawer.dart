import 'package:material_ui/material_ui.dart';

import '../../core/app_language.dart';
import '../../core/course_sections.dart';
import '../../theme/app_theme.dart';

class CourseSectionsDrawer extends StatelessWidget {
  const CourseSectionsDrawer({
    super.key,
    required this.selectedIndex,
    required this.selectedSectionId,
    required this.onSelectTab,
    required this.onSelectSection,
    this.language = AppLanguage.en,
    this.onLanguageChanged,
  });

  final int selectedIndex;
  final CourseSectionId? selectedSectionId;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<CourseSectionId> onSelectSection;
  final AppLanguage language;
  final ValueChanged<AppLanguage>? onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary.withValues(alpha: 0.16),
                    scheme.secondary.withValues(alpha: 0.10),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          color: scheme.onPrimary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.courseLecturesTitle(context),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.drawerSubtitle(context),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                children: [
                  _SectionLabel(AppStrings.workspace(context)),
                  _NavTile(
                    icon: Icons.chat_bubble_rounded,
                    title: AppStrings.ragChatQuery(context),
                    subtitle: AppStrings.askGrounded(context),
                    selected: selectedSectionId == null && selectedIndex == 0,
                    onTap: () => onSelectTab(0),
                  ),
                  _NavTile(
                    icon: Icons.hub_rounded,
                    title: AppStrings.documentDataflow(context),
                    subtitle: AppStrings.preprocessingToVector(context),
                    selected: selectedSectionId == null && selectedIndex == 2,
                    onTap: () => onSelectTab(2),
                  ),
                  const SizedBox(height: 12),
                  _SectionLabel(AppStrings.courseLectures(context)),
                  for (final section in CourseSections.all)
                    _NavTile(
                      icon: section.icon,
                      title: section.title,
                      subtitle: '${section.lectureTag} · ${section.subtitle}',
                      selected: selectedSectionId == section.id,
                      onTap: () => onSelectSection(section.id),
                    ),
                ],
              ),
            ),
            if (onLanguageChanged != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: _LanguageToggle(
                  language: language,
                  onChanged: onLanguageChanged!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.language, required this.onChanged});

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isArabic = language == AppLanguage.ar;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.appLanguage(context),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'EN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isArabic ? scheme.onSurfaceVariant : scheme.primary,
                ),
              ),
              const SizedBox(width: 6),
              Switch.adaptive(
                value: isArabic,
                onChanged: (value) {
                  onChanged(value ? AppLanguage.ar : AppLanguage.en);
                },
                activeThumbColor: scheme.primary,
                activeTrackColor: scheme.primary.withValues(alpha: 0.35),
                inactiveThumbColor: scheme.primary,
                inactiveTrackColor: scheme.primary.withValues(alpha: 0.20),
              ),
              const SizedBox(width: 6),
              Text(
                'عربي',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isArabic ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                isArabic
                    ? AppStrings.arabic(context)
                    : AppStrings.english(context),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.primary : scheme.onSurface;
    final subFg = selected
        ? scheme.primary.withValues(alpha: 0.82)
        : scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.ease,
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? scheme.primary.withValues(alpha: 0.18)
                : Colors.transparent,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primary.withValues(alpha: 0.14)
                        : scheme.surfaceContainerHighest.withValues(
                            alpha: 0.45,
                          ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: fg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontSize: 13.5,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: subFg,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedOpacity(
                  duration: AppMotion.fast,
                  opacity: selected ? 1 : 0,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
