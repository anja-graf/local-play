import 'package:flutter/material.dart';

import '../../core/game/models/game_type.dart';

/// Presentation metadata only. The game definition remains the authority for
/// supported player counts and game construction.
class GalleryDetails {
  const GalleryDetails(
    this.background,
    this.secondary,
    this.accent,
    this.rules, {
    this.otherNames = const [],
  });

  final Color background;
  final Color secondary;
  final Color accent;
  final Map<String, String> rules;
  final List<String> otherNames;

  static GalleryDetails forType(GameType type) => _details[type]!;

  String rulesFor(String language) => rules[language] ?? rules['en']!;
  bool hasRulesFor(String language) => rules.containsKey(language);
}

const _details = <GameType, GalleryDetails>{
  GameType.freePlay: GalleryDetails(
    Color(0xff23463c),
    Color(0xff487467),
    Color(0xffe6d9b7),
    {
      'en': 'Agree on your own rules. Draw cards, play them face up or face down, take cards from the table, or give them to another player. The host can deal, shuffle and collect the deck. There is no automatic winner.',
      'de': 'Legt eure eigenen Regeln fest. Zieht Karten, spielt sie offen oder verdeckt aus, nehmt Karten vom Tisch oder gebt sie weiter. Der Host kann austeilen, mischen und alle Karten einsammeln. Es gibt keinen automatischen Gewinner.',
      'sv': 'Bestäm era egna regler. Dra kort, spela dem öppet eller dolt, ta kort från bordet eller ge dem till andra. Värden kan dela ut, blanda och samla in korten. Ingen vinnare utses automatiskt.',
    },
  ),
  GameType.president: GalleryDetails(
    Color(0xff47334e),
    Color(0xff79556e),
    Color(0xfff0cc84),
    {
      'en': 'Be the first to empty your hand. Play a single card or a group of the same rank. Beat the previous play with the same number of higher cards, or pass. Threes are lowest and twos are highest. After everyone else passes, a new trick begins. On your turn, four equal cards are a bomb that beats any smaller group; a higher bomb beats a lower bomb.',
      'de': 'Werde als Erste oder Erster alle Karten los. Spiele eine einzelne Karte oder mehrere gleichen Ranges. Überbiete den vorherigen Zug mit gleich vielen höheren Karten oder passe. Dreien sind am niedrigsten, Zweien am höchsten. Danach beginnt ein neuer Stich. Im eigenen Zug schlagen vier gleichrangige Karten als Bombe jede kleinere Gruppe; eine höhere Bombe schlägt eine niedrigere.',
      'sv': 'Bli först av med alla kort. Spela ett kort eller flera kort av samma valör. Slå föregående drag med lika många högre kort eller passa. Treor är lägst och tvåor högst. När alla andra passat börjar ett nytt stick. På din tur slår fyra kort av samma valör som bomb alla mindre grupper; en högre bomb slår en lägre.',
    },
    otherNames: ['Arschloch', 'Asshole', 'Scum'],
  ),
  GameType.blackjack: GalleryDetails(
    Color(0xff173e35),
    Color(0xff387359),
    Color(0xffeed18c),
    {
      'en': 'Try to beat the dealer without going over 21. Hit to draw a card or stand to keep your total. Face cards count as 10; aces count as 1 or 11. The dealer draws until reaching at least 17. Each player is compared separately with the dealer. The next round starts automatically after the results.',
      'de': 'Schlage den Dealer, ohne 21 zu überschreiten. Ziehe eine weitere Karte (Hit) oder bleibe stehen (Stand). Bildkarten zählen 10, Asse 1 oder 11. Der Dealer zieht bis mindestens 17. Jedes Ergebnis wird separat mit dem Dealer verglichen. Nach der Ergebnisanzeige beginnt automatisch die nächste Runde.',
      'sv': 'Försök slå dealern utan att gå över 21. Dra ett kort (Hit) eller stanna (Stand). Klädda kort är värda 10 och ess 1 eller 11. Dealern drar till minst 17. Varje spelares resultat jämförs separat med dealerns. Nästa omgång börjar automatiskt efter resultatvisningen.',
    },
    otherNames: ['21', 'Twenty-one'],
  ),
  GameType.werewolf: GalleryDetails(
    Color(0xff24252c),
    Color(0xff703733),
    Color(0xffead9ab),
    {
      'en': 'Each player receives a secret role: werewolf, seer or villager. At night, werewolves choose a victim and the seer investigates someone. During the day, discuss and vote. Villagers win when all werewolves are eliminated; werewolves win when they equal or outnumber the remaining villagers.',
      'de': 'Alle erhalten eine geheime Rolle: Werwolf, Seher oder Dorfbewohner. Nachts wählen die Werwölfe ein Opfer und der Seher untersucht jemanden. Tagsüber diskutiert und stimmt ihr ab. Das Dorf gewinnt, wenn alle Werwölfe ausgeschieden sind. Die Werwölfe gewinnen bei Gleichstand oder Überzahl.',
      'sv': 'Alla får en hemlig roll: varulv, siare eller bybo. På natten väljer varulvarna ett offer och siaren undersöker någon. På dagen diskuterar ni och röstar. Byn vinner när alla varulvar är utslagna; varulvarna vinner när de är lika många som eller fler än övriga spelare.',
    },
    otherNames: ['Werwolf', 'Werewolves', 'Varulv'],
  ),
  GameType.uno: GalleryDetails(
    Color(0xffa33142),
    Color(0xffde674e),
    Color(0xffffd66f),
    {
      'en': 'Match the top card by colour or value, or play a wild card. Draw if you cannot or do not want to play. Action cards skip, reverse or make the next player draw. Call UNO when you have one card left. The first player to empty their hand wins.',
      'de': 'Spiele eine Karte mit passender Farbe oder passendem Wert oder einen Joker. Ziehe, wenn du nicht spielen kannst oder möchtest. Aktionskarten lassen aussetzen, wechseln die Richtung oder lassen andere ziehen. Rufe UNO bei einer letzten Karte. Wer zuerst keine Karten mehr hat, gewinnt.',
      'sv': 'Matcha översta kortets färg eller värde, eller spela ett valfritt färgkort. Dra om du inte kan eller vill spela. Specialkort hoppar över, vänder riktningen eller låter nästa spelare dra. Säg UNO när du har ett kort kvar. Först utan kort vinner.',
    },
  ),
  GameType.ludo: GalleryDetails(
    Color(0xff284f66),
    Color(0xff477d8a),
    Color(0xfff0d998),
    {
      'en': 'Roll the die and move one of your four pieces around the board towards home. A six lets you bring a piece out. Landing on an opponent can send their piece back to its starting area. The first player to bring all four pieces home wins.',
      'de': 'Würfle und bewege eine deiner vier Figuren über das Brett ins Ziel. Mit einer Sechs kannst du eine Figur heraussetzen. Landest du auf einer gegnerischen Figur, kann diese zurück zum Start geschickt werden. Wer zuerst alle vier Figuren ins Ziel bringt, gewinnt.',
      'sv': 'Slå tärningen och flytta en av dina fyra pjäser runt brädet till mål. En sexa låter dig ta ut en pjäs. Landar du på en motståndare kan dennes pjäs skickas tillbaka till start. Först med alla fyra pjäser i mål vinner.',
    },
  ),
  GameType.poker: GalleryDetails(
    Color(0xff17473d),
    Color(0xff43816a),
    Color(0xffebcc83),
    {
      'en': "No-limit Texas Hold'em with virtual chips. Each player gets two private cards. Bet, check, call, raise, fold or go all-in through four betting rounds. Make the best five-card hand using your cards and the five community cards. Side pots keep all-in players eligible only for matched contributions. Blinds stay constant and rotate. Chips carry over between hands until one player remains.",
      'de': 'No-Limit Texas Hold’em mit virtuellen Chips. Jeder erhält zwei private Karten. In vier Setzrunden könnt ihr setzen, checken, mitgehen, erhöhen, passen oder All-in gehen. Die besten fünf aus den eigenen und fünf Gemeinschaftskarten zählen. Nebenpots begrenzen die Gewinne von All-in-Spielern auf gedeckte Einsätze. Die Blinds bleiben konstant und rotieren. Die Chips bleiben bis zum Turniersieg erhalten.',
      'sv': 'No-limit Texas Hold’em med virtuella marker. Alla får två privata kort. Satsa, checka, syna, höj, lägg dig eller gå all-in under fyra satsningsrundor. Den bästa femkortshanden vinner. Sidopotter fördelas efter matchade insatser. Mörkarna är konstanta och roterar. Markerna behålls mellan händerna tills en spelare återstår.',
    },
    otherNames: ["Texas Hold'em"],
  ),
  GameType.explodingKittens: GalleryDetails(
    Color(0xff834337),
    Color(0xffc77758),
    Color(0xffffe0ac),
    {
      'en': 'Play optional action cards, then draw to end your turn. Avoid Exploding Kittens: use a Defuse to survive and put the kitten back in the deck, or be eliminated. Use Skip, Attack, Shuffle, Favor, See the Future, Nope and card combinations to stay alive. The last surviving player wins.',
      'de': 'Spiele nach Wunsch Aktionskarten und ziehe dann, um deinen Zug zu beenden. Ziehst du ein Exploding Kitten, brauchst du eine Defuse-Karte, um es zurückzulegen und zu überleben. Nutze Aussetzen, Angriff, Mischen, Gefallen, Zukunft, Nope und Kartenkombinationen. Wer zuletzt übrig bleibt, gewinnt.',
      'sv': 'Spela valfria actionkort och dra sedan ett kort för att avsluta turen. Drar du en Exploding Kitten måste du använda ett Defuse-kort och lägga tillbaka katten, annars åker du ut. Använd specialkort och kortkombinationer för att överleva. Den sista överlevande vinner.',
    },
  ),
};
