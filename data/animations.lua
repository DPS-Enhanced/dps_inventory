-- DPS 2026-10-15: named presets used by items.lua (anim = 'eating', prop = 'cup' ...).
-- Vendor file had only 'eating' and 'burger'. Dicts and props are base-game (rpemotes offsets).
return {
	anim = {
		['eating'] = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
		['eating_bowl'] = { dict = 'anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1', clip = 'base_idle' },
		['drinking'] = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
		['drinking_bottle'] = { dict = 'amb@world_human_drinking@beer@male@idle_a', clip = 'idle_e' },
		['smoking'] = { dict = 'amb@world_human_smoking@male@male_a@idle_a', clip = 'idle_a' },
	},
	prop = {
		['burger'] = { model = `prop_cs_burger_01`, pos = vec3(0.02, 0.02, -0.02), rot = vec3(0.0, 0.0, 0.0) },
		['donut'] = { model = `prop_amb_donut`, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0), bone = 18905 },
		['sandwich'] = { model = `prop_sandwich_01`, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0), bone = 18905 },
		['bowl'] = { model = `prop_cs_bowl_01b`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 60309 },
		['cup'] = { model = `p_amb_coffeecup_01`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['plastic_cup'] = { model = `prop_plastic_cup_02`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['bottle'] = { model = `prop_ld_flow_bottle`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['can'] = { model = `prop_ecola_can`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['sake'] = { model = `prop_sake_bottle`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['cig'] = { model = `prop_cs_ciggy_01`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
		['beer'] = { model = `prop_amb_beer_bottle`, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), bone = 28422 },
	}
}
