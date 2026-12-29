/obj/effect/proc_holder/spell/invoked/projectile/divineblast/unholyblast
	name = "Unholy Blast"
	desc = "Channel unholy power and sunder the unbelievers. Deals additional damage to wretched conformists and Psydonites! \n\
	Damage is increased by 100% versus simple-minded creechurs.\n\
	Can be fired in an arc over an ally's head with a mage's staff, spellbook or psicross on arc intent. It will deals 25% less damage that way."
	projectile_type = /obj/projectile/energy/unholyblast
	invocations = list("Fortschritt macht!")

/obj/projectile/energy/unholyblast
	name = "Unholy Blast"
	icon_state = "divine_blast"
	damage = 20 // wont do much to a heretical worshipper
	woundclass = BCLASS_CUT // I REALLY wanted to do cut
	nodamage = FALSE
	npc_simple_damage_mult = 2 // The Simple Skele Gibber
	hitsound = 'sound/magic/churn.ogg'
	speed = 1

/obj/projectile/energy/unholyblast/arc
	name = "Arced Unholy Blast"
	damage = 15 // Slightly lower base damage
	arcshot = TRUE

/obj/effect/proc_holder/spell/invoked/projectile/divineblast/unholyblast/cast(list/targets, mob/user = user)
	var/mob/living/carbon/human/H = user
	var/datum/intent/a_intent = H.a_intent
	if(istype(a_intent, /datum/intent/special/magicarc))
		projectile_type = /obj/projectile/energy/unholyblast/arc
	else
		projectile_type = /obj/projectile/energy/unholyblast
	. = ..()

/obj/projectile/energy/unholyblast/on_hit(target)
	. = ..()
	if(isliving(target))
		var/mob/living/victim = target
		if(victim.mob_biotypes & MOB_UNDEAD)
			damage += 20
	if(ishuman(target))
		var/mob/living/carbon/human/victim = target
		if(istype(victim.patron, /datum/patron/divine))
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
				if(/datum/patron/inhumen/baotha)
					victim.adjustToxLoss(10)
					victim.Dizzy(5)
				if(/datum/patron/inhumen/matthios)
					if(HAS_TRAIT(victim, TRAIT_NOBLE))
						damage += 10 
						victim.adjust_fire_stacks(4)
					victim.adjust_fire_stacks(2)
					victim.ignite_mob()
				if(/datum/patron/inhumen/graggar)
					victim.visible_message(span_warning("A splatter of blood covers [victim]'s face!"), span_warning("A glob of blood splatters my vision!"))
					victim.Dizzy(5)
					victim.blur_eyes(5)
				if(/datum/patron/inhumen/zizo)
					if(istype(victim.patron, /datum/patron/divine/necra)) //Hilarious
						victim.adjust_fire_stacks(6)
						victim.ignite_mob()
					victim.Slowdown(3)
					victim.visible_message(span_warning("Seething ambition sears within [victim]'s mind!"), span_warning("Visions of ambition sear into my mind!"))
	else
		return




