import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/widgets/table_activity_layer.dart';

void main() {
  test('history names public cards without serial numbers', () {
    expect(historyCardName('G7_24'), 'Green 7');
    expect(historyCardName('RA2_5'), 'Red Draw Two');
    expect(historyCardName('W4_4'), 'Wild Draw Four');
    expect(historyCardName('heart_ace'), 'Ace of hearts');
    expect(historyCardName('see_the_future_8'), 'See The Future');
  });
  test('history preserves public selection and hides secret cards', () {
    final view = GameViewState(
      gameType: GameType.freePlay,
      phase: GamePhase.playing,
      title: 'Free Play',
      status: '',
      you: 'a',
      players: const [
        PlayerView(id: 'a', name: 'Alice'),
        PlayerView(id: 'b', name: 'Bob'),
      ],
    );
    expect(
      activityHistoryText(view, {
        'actor': 'a',
        'kind': 'play',
        'label': 'Played face up',
        'cards': ['heart_ace', 'spade_king'],
      }),
      'Alice Played face up: Ace of hearts, King of spades',
    );
    expect(
      activityHistoryText(view, {
        'actor': 'a',
        'kind': 'play',
        'label': 'Played face down',
        'count': 2,
      }),
      'Alice Played 2 cards face down',
    );
    expect(
      activityHistoryText(view, {
        'actor': 'a',
        'kind': 'give',
        'label': 'Gave 1 card(s)',
        'target': 'b',
        'count': 1,
      }),
      'Alice Gave 1 card to Bob',
    );
  });
}
