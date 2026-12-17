// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Tankodrom Arena`
  String get appTitle {
    return Intl.message(
      'Tankodrom Arena',
      name: 'appTitle',
      desc: '',
      args: [],
    );
  }

  /// `Play`
  String get play {
    return Intl.message('Play', name: 'play', desc: '', args: []);
  }

  /// `No bots`
  String get playNoBots {
    return Intl.message('No bots', name: 'playNoBots', desc: '', args: []);
  }

  /// `Training`
  String get playTraining {
    return Intl.message('Training', name: 'playTraining', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Sound`
  String get sound {
    return Intl.message('Sound', name: 'sound', desc: '', args: []);
  }

  /// `Effects`
  String get effects {
    return Intl.message('Effects', name: 'effects', desc: '', args: []);
  }

  /// `Vibration`
  String get vibration {
    return Intl.message('Vibration', name: 'vibration', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `ID: {id}`
  String profileId(Object id) {
    return Intl.message('ID: $id', name: 'profileId', desc: '', args: [id]);
  }

  /// `Nickname: {nickname}`
  String profileNickname(Object nickname) {
    return Intl.message(
      'Nickname: $nickname',
      name: 'profileNickname',
      desc: '',
      args: [nickname],
    );
  }

  /// `Level: {level}`
  String profileLevel(Object level) {
    return Intl.message(
      'Level: $level',
      name: 'profileLevel',
      desc: '',
      args: [level],
    );
  }

  /// `Rating: {rating}`
  String profileRating(Object rating) {
    return Intl.message(
      'Rating: $rating',
      name: 'profileRating',
      desc: '',
      args: [rating],
    );
  }

  /// `Experience: {experience}`
  String profileExperience(Object experience) {
    return Intl.message(
      'Experience: $experience',
      name: 'profileExperience',
      desc: '',
      args: [experience],
    );
  }

  /// `Loading...`
  String get loading {
    return Intl.message('Loading...', name: 'loading', desc: '', args: []);
  }

  /// `Error: {error}`
  String error(Object error) {
    return Intl.message(
      'Error: $error',
      name: 'error',
      desc: '',
      args: [error],
    );
  }

  /// `Connection to the server was lost`
  String get connectionLost {
    return Intl.message(
      'Connection to the server was lost',
      name: 'connectionLost',
      desc: '',
      args: [],
    );
  }

  /// `Battle: Tankodrom Arena`
  String get battleTitle {
    return Intl.message(
      'Battle: Tankodrom Arena',
      name: 'battleTitle',
      desc: '',
      args: [],
    );
  }

  /// `Match finished`
  String get matchFinished {
    return Intl.message(
      'Match finished',
      name: 'matchFinished',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get cancelled {
    return Intl.message('Cancelled', name: 'cancelled', desc: '', args: []);
  }

  /// `You won!`
  String get youWon {
    return Intl.message('You won!', name: 'youWon', desc: '', args: []);
  }

  /// `You lost!`
  String get youLost {
    return Intl.message('You lost!', name: 'youLost', desc: '', args: []);
  }

  /// `Play again`
  String get playAgain {
    return Intl.message('Play again', name: 'playAgain', desc: '', args: []);
  }

  /// `Back to menu`
  String get backToMenu {
    return Intl.message('Back to menu', name: 'backToMenu', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Battle cancelled`
  String get battleCancelled {
    return Intl.message(
      'Battle cancelled',
      name: 'battleCancelled',
      desc: '',
      args: [],
    );
  }

  /// `The server is not responding. Please try again`
  String get battleUnavailable {
    return Intl.message(
      'The server is not responding. Please try again',
      name: 'battleUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Battle ready, wait a sec.`
  String get battleReadyWait {
    return Intl.message(
      'Battle ready, wait a sec.',
      name: 'battleReadyWait',
      desc: '',
      args: [],
    );
  }

  /// `({seconds} s)`
  String secondsRemaining(Object seconds) {
    return Intl.message(
      '($seconds s)',
      name: 'secondsRemaining',
      desc: '',
      args: [seconds],
    );
  }

  /// `Failed to load locale. Please try again later.`
  String get localeLoadingError {
    return Intl.message(
      'Failed to load locale. Please try again later.',
      name: 'localeLoadingError',
      desc: '',
      args: [],
    );
  }

  /// `Players: {count}`
  String gamePlayers(Object count) {
    return Intl.message(
      'Players: $count',
      name: 'gamePlayers',
      desc: '',
      args: [count],
    );
  }

  /// `Game over`
  String get gameOver {
    return Intl.message('Game over', name: 'gameOver', desc: '', args: []);
  }

  /// `You are out`
  String get gameEliminated {
    return Intl.message(
      'You are out',
      name: 'gameEliminated',
      desc: '',
      args: [],
    );
  }

  /// `Play again`
  String get gameRestart {
    return Intl.message('Play again', name: 'gameRestart', desc: '', args: []);
  }

  /// `Back to lobby`
  String get gameBackToLobby {
    return Intl.message(
      'Back to lobby',
      name: 'gameBackToLobby',
      desc: '',
      args: [],
    );
  }

  /// `Edit profile`
  String get editProfile {
    return Intl.message(
      'Edit profile',
      name: 'editProfile',
      desc: '',
      args: [],
    );
  }

  /// `Nickname`
  String get nicknameLabel {
    return Intl.message('Nickname', name: 'nicknameLabel', desc: '', args: []);
  }

  /// `3–16 characters: letters, digits, _ and -`
  String get nicknameHint {
    return Intl.message(
      '3–16 characters: letters, digits, _ and -',
      name: 'nicknameHint',
      desc: '',
      args: [],
    );
  }

  /// `Nickname must be 3–16 characters: letters, digits, _ and -`
  String get nicknameInvalid {
    return Intl.message(
      'Nickname must be 3–16 characters: letters, digits, _ and -',
      name: 'nicknameInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Avatar`
  String get avatarLabel {
    return Intl.message('Avatar', name: 'avatarLabel', desc: '', args: []);
  }

  /// `None`
  String get avatarNone {
    return Intl.message('None', name: 'avatarNone', desc: '', args: []);
  }

  /// `Gravatar`
  String get avatarGravatar {
    return Intl.message('Gravatar', name: 'avatarGravatar', desc: '', args: []);
  }

  /// `Email for Gravatar`
  String get emailLabel {
    return Intl.message(
      'Email for Gravatar',
      name: 'emailLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid email`
  String get emailInvalid {
    return Intl.message(
      'Enter a valid email',
      name: 'emailInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Profile saved`
  String get profileSaved {
    return Intl.message(
      'Profile saved',
      name: 'profileSaved',
      desc: '',
      args: [],
    );
  }

  /// `Rating`
  String get gameRating {
    return Intl.message('Rating', name: 'gameRating', desc: '', args: []);
  }

  /// `Player`
  String get ratingPlayer {
    return Intl.message('Player', name: 'ratingPlayer', desc: '', args: []);
  }

  /// `Hits`
  String get ratingHitsDealt {
    return Intl.message('Hits', name: 'ratingHitsDealt', desc: '', args: []);
  }

  /// `Taken`
  String get ratingHitsTaken {
    return Intl.message('Taken', name: 'ratingHitsTaken', desc: '', args: []);
  }

  /// `Kills`
  String get ratingEliminations {
    return Intl.message(
      'Kills',
      name: 'ratingEliminations',
      desc: '',
      args: [],
    );
  }

  /// `No data yet`
  String get ratingEmpty {
    return Intl.message('No data yet', name: 'ratingEmpty', desc: '', args: []);
  }

  /// `out`
  String get ratingOut {
    return Intl.message('out', name: 'ratingOut', desc: '', args: []);
  }

  /// `Battle history`
  String get historyTitle {
    return Intl.message(
      'Battle history',
      name: 'historyTitle',
      desc: '',
      args: [],
    );
  }

  /// `No battles yet`
  String get historyEmpty {
    return Intl.message(
      'No battles yet',
      name: 'historyEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Participants: {count}`
  String historyParticipants(Object count) {
    return Intl.message(
      'Participants: $count',
      name: 'historyParticipants',
      desc: '',
      args: [count],
    );
  }

  /// `{minutes} min {seconds} s`
  String historyDuration(Object minutes, Object seconds) {
    return Intl.message(
      '$minutes min $seconds s',
      name: 'historyDuration',
      desc: '',
      args: [minutes, seconds],
    );
  }

  /// `Dealt`
  String get historyDealt {
    return Intl.message('Dealt', name: 'historyDealt', desc: '', args: []);
  }

  /// `Taken`
  String get historyTaken {
    return Intl.message('Taken', name: 'historyTaken', desc: '', args: []);
  }

  /// `Eliminated`
  String get historyEliminations {
    return Intl.message(
      'Eliminated',
      name: 'historyEliminations',
      desc: '',
      args: [],
    );
  }

  /// `In battle`
  String get exitInBattle {
    return Intl.message('In battle', name: 'exitInBattle', desc: '', args: []);
  }

  /// `Eliminated`
  String get exitEliminated {
    return Intl.message(
      'Eliminated',
      name: 'exitEliminated',
      desc: '',
      args: [],
    );
  }

  /// `Left`
  String get exitLeft {
    return Intl.message('Left', name: 'exitLeft', desc: '', args: []);
  }

  /// `Disconnected`
  String get exitDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'exitDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Idle`
  String get exitIdle {
    return Intl.message('Idle', name: 'exitIdle', desc: '', args: []);
  }

  /// `Did not join`
  String get exitNotStarted {
    return Intl.message(
      'Did not join',
      name: 'exitNotStarted',
      desc: '',
      args: [],
    );
  }

  /// `Survived to the end`
  String get exitBattleFinished {
    return Intl.message(
      'Survived to the end',
      name: 'exitBattleFinished',
      desc: '',
      args: [],
    );
  }

  /// `Battle`
  String get detailsTitle {
    return Intl.message('Battle', name: 'detailsTitle', desc: '', args: []);
  }

  /// `Player`
  String get detailsPlayer {
    return Intl.message('Player', name: 'detailsPlayer', desc: '', args: []);
  }

  /// `Statistics`
  String get statsTitle {
    return Intl.message('Statistics', name: 'statsTitle', desc: '', args: []);
  }

  /// `Battles`
  String get statsBattles {
    return Intl.message('Battles', name: 'statsBattles', desc: '', args: []);
  }

  /// `Survived`
  String get statsSurvived {
    return Intl.message('Survived', name: 'statsSurvived', desc: '', args: []);
  }

  /// `Eliminations`
  String get statsEliminations {
    return Intl.message(
      'Eliminations',
      name: 'statsEliminations',
      desc: '',
      args: [],
    );
  }

  /// `Hits dealt`
  String get statsHitsDealt {
    return Intl.message(
      'Hits dealt',
      name: 'statsHitsDealt',
      desc: '',
      args: [],
    );
  }

  /// `Hits taken`
  String get statsHitsTaken {
    return Intl.message(
      'Hits taken',
      name: 'statsHitsTaken',
      desc: '',
      args: [],
    );
  }

  /// `Best battle: {eliminations} eliminations`
  String statsBest(Object eliminations) {
    return Intl.message(
      'Best battle: $eliminations eliminations',
      name: 'statsBest',
      desc: '',
      args: [eliminations],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'de'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'uk'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
