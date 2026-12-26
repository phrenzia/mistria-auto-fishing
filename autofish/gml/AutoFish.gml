// Mistria Auto Fishing
//
// You cast, and when a fish bites the line is pulled in for you. The mod only makes that one click, at the
// right moment. Which fish bites, the skill points, the energy and the catch itself are all the game's own.

#macro AUTOFISH_VERSION "0.1.0"
#macro AUTOFISH_NAME "autofish"
// Frames between the bite and the pull, so you still see it bite. The game gives 18 frames at the very least.
#macro AUTOFISH_WAIT 10

function autofish_rt() {
    if (global[$ "__autofish"] == undefined) { global.__autofish = { registered: false, on: undefined, waited: 0 }; }
    return global.__autofish;
}
function autofish_register_callbacks() {
    var _rt = autofish_rt();
    if (_rt.registered) { return; }
    _rt.registered = true;
    mmapi_register(autofish_tick);
}
// Setting in mod_data/autofish/autofish.json
function autofish_on() {
    var _rt = autofish_rt();
    if (_rt.on == undefined) {
        var _c = { auto_catch: mmapi_config_bool(mmapi_config_read_valid(AUTOFISH_NAME, 1), "auto_catch", true) };
        mmapi_config_write(AUTOFISH_NAME, 1, _c);
        _rt.on = _c.auto_catch;
    }
    return _rt.on;
}

// Your line while it lies in the water with a fish on it, undefined at any other time.
function autofish_line() {
    if (!instance_exists(obj_ari) || !instance_exists(obj_bobber) || obj_ari.fsm.current_state_id() != PlayerState.Fishing) { return undefined; }
    var _line = obj_ari.fsm.current_state()[$ "internal_fsm"];
    if (_line == undefined || _line.current_state_id() != FishingState.Wait || _line.next_state != undefined) { return undefined; }
    return obj_bobber.fsm.current_state_id() == BobberState.InWater ? _line : undefined;
}
function autofish_tick() {
    var _rt = autofish_rt();
    if (!instance_exists(Game) || global[$ "__fishing"] == undefined || FISHING.bite_timer <= 0 || FISHING.interested_fish == undefined) { _rt.waited = 0; return; }
    if (!autofish_on() || game_paused()) { return; }
    var _line = autofish_line();
    if (_line == undefined) { return; }
    _rt.waited++;
    if (_rt.waited >= AUTOFISH_WAIT || FISHING.bite_timer <= 4) {
        _rt.waited = 0;
        autofish_pull(_line);
    }
}
// Lets the game take its own "the button is down" step, with only this one step seeing the button.
function autofish_pull(_line) {
    var _check = INPUT.check;
    INPUT.check = autofish_button;
    try { _line.step(); } catch (_err) { INPUT.check = _check; throw _err; }
    INPUT.check = _check;
}
function autofish_button(_id) { return _id == InputId.UseToolCharged; }

mmapi_mod_declare(AUTOFISH_NAME, AUTOFISH_VERSION);
autofish_register_callbacks();
