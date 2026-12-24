enum AudioBgm {
  menu('audio/bgm/menu_theme.mp3'),
  kitchenRound('audio/bgm/kitchen_round.ogg'),
  roundSummary('audio/bgm/round_summary.mp3');

  const AudioBgm(this.assetPath);

  final String assetPath;
}

enum AudioSfx {
  uiClick('audio/sfx/ui_click.wav', Duration(milliseconds: 600)),
  basketAdd('audio/sfx/basket_add.wav', Duration(milliseconds: 900)),
  basketReturn('audio/sfx/basket_return.wav', Duration(milliseconds: 900)),
  ingredientPlace(
    'audio/sfx/ingredient_place.wav',
    Duration(milliseconds: 900),
  ),
  knifeChop('audio/sfx/knife_chop.wav', Duration(milliseconds: 900)),
  oilSizzle('audio/sfx/oil_sizzle.wav', Duration(seconds: 2)),
  tiltWarning('audio/sfx/tilt_warning.wav', Duration(milliseconds: 900)),
  countdownTick('audio/sfx/countdown_tick.wav', Duration(milliseconds: 600)),
  servingChime('audio/sfx/serving_chime.wav', Duration(seconds: 2)),
  roundEnd('audio/sfx/round_end.wav', Duration(seconds: 2)),
  munch('audio/sfx/munch.wav', Duration(milliseconds: 1200));

  const AudioSfx(this.assetPath, this.poolReleaseDelay);

  final String assetPath;
  final Duration poolReleaseDelay;
}
