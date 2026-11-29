import 'package:macss_cli/src/version.dart';
import 'package:modular_cli_sdk/modular_cli_sdk.dart';

/// A [CliReleaseSource] that never touches the network.
///
/// It answers as GitHub would on a machine that is already up to date: the
/// latest release carries the tag of the version under test. `doctor` and
/// `upgrade` therefore run past the lookup the way they do after a successful
/// one, instead of stopping at a lookup failure. [calls] records every lookup
/// so a test can prove the source it injected is the one that was asked.
class FakeReleaseSource implements CliReleaseSource {
  final List<String> calls = <String>[];

  @override
  Future<CliRelease?> latestRelease(String repository) async {
    calls.add('latestRelease($repository)');
    return const CliRelease(tagName: 'v$macssVersion', assets: []);
  }

  @override
  Future<List<CliRelease>> listReleases(String repository) async {
    calls.add('listReleases($repository)');
    return const [CliRelease(tagName: 'v$macssVersion', assets: [])];
  }
}
