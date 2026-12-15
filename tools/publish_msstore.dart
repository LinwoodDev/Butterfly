import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

String releaseNotes(String version, bool nightly, String changelog) {
  if (changelog.trim().isEmpty) throw FormatException('Empty changelog');
  final title = nightly ? 'Butterfly Nightly' : 'Butterfly';
  final link = '\n\nhttps://linwood.dev/butterfly/$version';
  var notes = '$title $version';
  final issue = RegExp(r' \(\[#\d+\]\(https://github.com/[^)]+\)\)');
  for (var line in const LineSplitter().convert(changelog)) {
    line = line.trim();
    if (line.isEmpty ||
        line.startsWith('Read more here:') ||
        line.startsWith('Changes since ')) {
      continue;
    }
    line = line
        .replaceAll(issue, '')
        .replaceAll('`', '')
        .replaceFirst(RegExp(r'^[-*] '), '• ');
    final candidate = '$notes\n$line';
    // Keep complete entries and the release link within the Store field limit.
    if (candidate.length + link.length > 1500) break;
    notes = candidate;
  }
  return notes + link;
}

void updateListings(Map<String, dynamic> draft, String notes) {
  final listings = draft['Listings'] ?? draft['listings'];
  if (listings is! Map || listings.isEmpty) {
    throw StateError('No Store listings in the draft');
  }
  // Update only the English changelog across all localized listings.
  for (final listing in listings.values) {
    if (listing.containsKey('BaseListing')) {
      listing['BaseListing']['ReleaseNotes'] = notes;
    } else {
      listing['baseListing']['releaseNotes'] = notes;
    }
  }
}

Future<String> _runStore(List<String> args) async {
  final result = await Process.run('msstore', args, stdoutEncoding: utf8);
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    // Never log the full command, which may contain the entire submission.
    throw StateError(
      'Microsoft Store command failed (exit ${result.exitCode})',
    );
  }
  return result.stdout as String;
}

Future<void> publish({
  required String product,
  required String channel,
  required String version,
  required String build,
  required Directory root,
  Future<String> Function(List<String>) runStore = _runStore,
}) async {
  final nightly = channel == 'nightly';
  if ((!nightly && channel != 'stable') || !RegExp(r'^\d+$').hasMatch(build)) {
    throw ArgumentError('Invalid release channel or build');
  }
  if (!nightly && version.contains('-')) {
    throw ArgumentError('Refusing to submit a prerelease as stable');
  }
  final [major, minor, patch] = version.split('-').first.split('.');
  final expected = '$major.$minor.${nightly ? build : patch}.0';
  final name =
      'LinwoodDevelopment.linwood-butterfly${nightly ? '-nightly' : ''}';
  final package = File.fromUri(root.uri.resolve('store/butterfly.msix'));
  final archive = ZipDecoder().decodeBytes(await package.readAsBytes());
  final manifest = archive.find('AppxManifest.xml')!;
  final identity = XmlDocument.parse(
    utf8.decode(manifest.content),
  ).rootElement.getElement('Identity');
  if (identity?.getAttribute('Name') != name ||
      identity?.getAttribute('Version') != expected) {
    throw StateError('Expected $name $expected, refusing upload');
  }

  final source = File.fromUri(
    root.uri.resolve('metadata/en-US/changelogs/$build.txt'),
  );
  final notes = releaseNotes(version, nightly, await source.readAsString());
  // The initial upload creates a fresh draft from the last published listing.
  await runStore([
    'publish',
    './app',
    '--appId',
    product,
    '--inputFile',
    package.absolute.path,
    '--noCommit',
  ]);
  final draft =
      jsonDecode(await runStore(['submission', 'get', product]))
          as Map<String, dynamic>;
  updateListings(draft, notes);
  await runStore(['submission', 'update', product, jsonEncode(draft)]);
  await runStore(['submission', 'publish', product]);
}

Future<void> main(List<String> args) async {
  final [product, channel, version, build] = args;
  await publish(
    product: product,
    channel: channel,
    version: version,
    build: build,
    root: Directory.current,
  );
}
