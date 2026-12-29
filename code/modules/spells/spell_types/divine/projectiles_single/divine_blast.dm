/obj/effect/proc_holder/spell/invoked/projectile/divineblast
	name = "Divine Blast"
	desc = "Shoot out a blast of divine power! Deals more damage to heretics(Psydonians/Inhumen) and Undead! \n\
	Damage is increased by 100% versus simple-minded creechurs.\n\
	Can be fired in an arc over an ally's head with a mage's staff, spellbook or psicross on arc intent. It will deals 25% less damage that way."
	clothes_req = FALSE
	range = 12
	projectile_type = /obj/projectile/energy/divineblast
	overlay_state = "divine_blast"
	sound = list('sound/magic/vlightning.ogg')
	active = FALSE
	releasedrain = 20
	chargedrain = 1
	chargetime = 0
	recharge_time = 5 SECONDS
	warnie = "spellwarning"
	no_early_release = TRUE
	movement_interrupt = FALSE
	invocations = list("Goettlichen macht!")
	invocation_type = "shout"
	glow_color = GLOW_COLOR_LIGHTNING
	glow_intensity = GLOW_INTENSITY_LOW
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/invokegen
	associated_skill = /datum/skill/magic/holy
	miracle = TRUE
	devotion_cost = 25

/obj/effect/proc_holder/spell/invoked/projectile/divineblast/cast(list/targets, mob/user = user)
	var/mob/living/carbon/human/H = user
	var/datum/intent/a_intent = H.a_intent
	if(istype(a_intent, /datum/intent/special/magicarc))
		projectile_type = /obj/projectile/energy/divineblast/arc
	else
		projectile_type = /obj/projectile/energy/divineblast
	. = ..()


/obj/projectile/energy/divineblast
	name = "Divine Blast"
	icon_state = "divine_blast"
	damage = 20 // wont do much to a divine worshipper
	woundclass = BCLASS_STAB // divine blade!
	nodamage = FALSE
	npc_simple_damage_mult = 2 // The Simple Skele Gibber
	hitsound = 'sound/magic/churn.ogg'
	speed = 1

/obj/projectile/energy/divineblast/arc
	name = "Arced Divine Blast"
	damage = 15 // Slightly lower base damage and barely matter due to low to hit but not a problem on acolyte / cleric.
	arcshot = TRUE

/obj/projectile/energy/divineblast/on_hit(target)
	. = ..()
	if(isliving(target))
		var/mob/living/victim = target
		if((victim.job in list("Templar", "Acolyte", "Bishop", "Martyr")))
			visible_message(span_warning("[src]'s power brushes off of [victim] with no harm!"))
			playsound(get_turf(victim), 'sound/magic/magic_nulled.ogg', 100)
			qdel(src)
			return BULLET_ACT_BLOCK
		if(victim.mob_biotypes & MOB_UNDEAD)
			damage += 20
	if(ishuman(target))
		var/mob/living/carbon/human/victim = target
		if(istype(victim.patron, /datum/patron/divine))
			if(victim in GLOB.excommunicated_players)
				damage += 20
		if(istype(victim.patron, /datum/patron/inhumen))
			damage += 20
		if(istype(victim.patron, /datum/patron/old_god))
			damage += 20
		if(HAS_TRAIT(victim, TRAIT_SILVER_WEAK))
			victim.visible_message("<font color='white'>The unholy strike weakens the curse temporarily!</font>")
			to_chat(victim, span_silver("Silver rebukes my presence! My vitae smolders, and my powers wane!"))
			victim.adjust_fire_stacks(2, /datum/status_effect/fire_handler/fire_stacks/sunder)
		var/mob/living/carbon/human/caster
		if (ishuman(firer))
			caster = firer
			switch(caster.get_true_patron()?.type)
				if(/datum/patron/divine/astrata)
					victim.adjust_fire_stacks(2)
					victim.ignite_mob()
				if(/datum/patron/divine/abyssor)
					victim.visible_message(span_warning("Water seeps from [victim]'s lips!"), span_warning("Choking water in my lungs!"))
					victim.Dizzy(5)
					victim.emote("drown")
				if(/datum/patron/divine/dendor)
					victim.Slowdown(2) // Shared with Ravox cuz immobilize + offbal is 2 strong
					victim.visible_message(span_warning("Roots coil around [victim]'s legs!"), span_warning("Roots tangle around my legs!"))
				if(/datum/patron/divine/necra)
					if(victim.mob_biotypes & MOB_UNDEAD)
						victim.adjust_fire_stacks(4)
						victim.ignite_mob()
				if(/datum/patron/divine/pestra)
					victim.vomit(stun = 0)
					victim.reagents.remove_reagent(/datum/reagent/medicine, 10)
					victim.visible_message(span_warning("[victim] expels some leeches out of them!"), span_warning("Something roils within me!"))
					new /obj/item/natural/worms/leech(get_turf(victim))
				if(/datum/patron/divine/eora)
					victim.blur_eyes(10)
				if(/datum/patron/divine/noc)
					victim.visible_message(span_warning("Moonlight engulfs [victim]"), span_warning("Moonlight engulfs me!"))
					for(var/obj/thing in range(0, victim))
						thing.extinguish()
					for(var/mob/other in range(0, victim)) // extinguish lights of target(zizo snuff pretty much but range 0 always)
						for(var/obj/thing in other.contents)
							thing.extinguish()
				if(/datum/patron/divine/ravox)
					victim.Slowdown(2)
				if(/datum/patron/divine/malum)
					victim.adjustFireLoss(10)
					victim.visible_message(span_warning("Singing flames lick at [victim]!"), span_warning("Malum's forge broils me!"))
	else
		return



