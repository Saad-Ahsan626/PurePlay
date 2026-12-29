import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/playlists/domain/entities/playlist.dart';
import 'package:pureplay/features/playlists/domain/entities/saved_item.dart';

SavedItem item(int id, String name, [int size = 100]) =>
    SavedItem(id: id, name: name, size: size);

void main() {
  List<SavedItem> relink(List<SavedItem> saved, List<SavedItem> library) =>
      SavedItemFinder(
        library,
      ).relink(saved, itemOf: (row) => row, moveTo: (_, row) => row);

  test('nothing changes while the files stay', () {
    final saved = [item(1, 'Alder'), item(9, 'Gone')];
    expect(relink(saved, [item(1, 'Alder')]), same(saved));
  });

  test('finds a moved file by name and size', () {
    expect(relink([item(1, 'Alder')], [item(7, 'Alder')]), [item(7, 'Alder')]);
    expect(relink([item(1, 'Alder')], [item(7, 'Alder', 5)]), [
      item(1, 'Alder'),
    ]);
  });

  test('follows a renamed file by its id', () {
    expect(relink([item(1, 'Alder')], [item(1, 'Oak')]), [item(1, 'Oak')]);
  });

  test('never turns into another file that got the same id', () {
    final now = relink([item(1, 'Alder')], [item(1, 'Oak', 5)]);
    expect(now, [item(-1, 'Alder')]);
    expect(relink(now, [item(1, 'Oak', 5), item(8, 'Alder')]), [
      item(8, 'Alder'),
    ]);
  });

  test('ids that were swapped are followed by name', () {
    expect(
      relink(
        [item(1, 'Alder', 5), item(2, 'Oak', 6)],
        [item(2, 'Alder', 5), item(1, 'Oak', 6)],
      ),
      [item(2, 'Alder', 5), item(1, 'Oak', 6)],
    );
  });

  test('the same file is not listed twice', () {
    expect(relink([item(1, 'A'), item(2, 'A')], [item(5, 'A')]), [
      item(5, 'A'),
    ]);
  });

  test('missing songs keep their place in a new order', () {
    final playlist = Playlist(
      id: 1,
      name: 'Trip',
      songs: [item(1, 'A'), item(2, 'Gone'), item(3, 'C'), item(4, 'D')],
    );
    expect(playlist.inOrder([4, 1, 3]).songs.map((s) => s.id), [4, 2, 1, 3]);
  });
}
