// -shots: pictures of the demo for the README, then quit
if (testing || !global.demo.shots) exit;
shot_step++;
switch (shot_step) {
    case 3600: surface_save(application_surface, "gmbignum_shot_short.png"); global.demo.style = BIGNUM_STYLE_WORDS; demo_buttons(); break;
    case 3602: surface_save(application_surface, "gmbignum_shot_words.png"); global.demo.warp = 100; demo_buttons(); break;
    case 4400: global.demo.style = BIGNUM_STYLE_SCIENTIFIC; global.demo.stress = true; demo_buttons(); break;
    case 4460: surface_save(application_surface, "gmbignum_shot_sci.png"); break;
    case 4470: game_end(); break;
}
