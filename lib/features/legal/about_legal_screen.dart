import 'package:flutter/material.dart';

import '../../app/localization/app_localizations.dart';
import '../../core/branding/resilient_solutions.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/game_tokens.dart';
import '../../core/widgets/copyright_footer.dart';

/// About / Legal — ownership, privacy summary, open-source licenses.
/// Version strings match [pubspec.yaml] `version: 0.1.0+1`.
class AboutLegalScreen extends StatelessWidget {
  const AboutLegalScreen({super.key});

  static const appVersion = '0.1.0';
  static const buildNumber = '1';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final bangla = loc.isBangla;

    return Scaffold(
      key: const Key('about-legal-screen'),
      appBar: AppBar(title: Text(loc.t('legal.aboutTitle'))),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: GameTokens.skyGradient),
        child: ListView(
          padding: const EdgeInsets.all(GameTokens.spaceLg),
          children: [
            Text(
              ResilientSolutions.productName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: GameTokens.ink,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(
              key: const Key('developer-credit'),
              bangla
                  ? ResilientSolutions.developedByBn
                  : ResilientSolutions.developedByEn,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: GameTokens.ocean,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceMd),
            CopyrightFooter(bangla: bangla),
            if (bangla) ...[
              const SizedBox(height: GameTokens.spaceXs),
              Text(
                ResilientSolutions.copyrightEn,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: GameTokens.locked,
                    ),
              ),
            ],
            const SizedBox(height: GameTokens.spaceLg),
            _InfoTile(
              label: loc.t('legal.version'),
              value: '$appVersion ($buildNumber)',
            ),
            _InfoTile(
              label: loc.t('legal.contentVersion'),
              value: AppConstants.contentVersion,
            ),
            _InfoTile(
              label: loc.t('legal.productStatement'),
              value: bangla
                  ? loc.t('legal.productStatementBody')
                  : ResilientSolutions.ownershipStatementEn,
            ),
            ListTile(
              key: const Key('privacy-information-button'),
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(loc.t('legal.privacyButton')),
              subtitle: Text(loc.t('legal.privacyButtonHint')),
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(loc.t('legal.privacyHeading')),
                    content: SingleChildScrollView(
                      child: Text(loc.t('legal.privacyDialog')),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(loc.t('common.confirm')),
                      ),
                    ],
                  ),
                );
              },
            ),
            ListTile(
              key: const Key('open-source-licenses-button'),
              leading: const Icon(Icons.article_outlined),
              title: Text(loc.t('legal.openSource')),
              subtitle: Text(loc.t('legal.openSourceHint')),
              onTap: () {
                showLicensePage(
                  context: context,
                  applicationName: ResilientSolutions.productName,
                  applicationVersion: appVersion,
                  applicationLegalese: bangla
                      ? ResilientSolutions.copyrightBn
                      : ResilientSolutions.copyrightEn,
                );
              },
            ),
            const SizedBox(height: GameTokens.spaceMd),
            Text(
              loc.t('legal.privacyHeading'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(loc.t('legal.privacyBody')),
            const SizedBox(height: GameTokens.spaceMd),
            Text(
              loc.t('legal.dataHeading'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(loc.t('legal.dataBody')),
            const SizedBox(height: GameTokens.spaceLg),
            Text(
              loc.t('legal.assetHeading'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: GameTokens.spaceSm),
            Text(loc.t('legal.assetBody')),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: GameTokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: GameTokens.ink,
                ),
          ),
          const SizedBox(height: GameTokens.spaceXs),
          Text(value),
        ],
      ),
    );
  }
}
