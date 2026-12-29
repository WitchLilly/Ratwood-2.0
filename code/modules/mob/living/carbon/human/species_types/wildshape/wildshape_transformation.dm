/mob/living/carbon/human/species/wildshape/death(gibbed, nocutscene = FALSE)
	if(untransform_on_death)
		wildshape_untransform(TRUE, gibbed)
	else
		. = ..()

/mob/living/carbon/human/proc/wildshape_transformation(shapepath)
	if(!mind)
		log_runtime("NO MIND ON [name] WHEN TRANSFORMING")
	Paralyze(1, ignore_canstun = TRUE)

	//before we shed our items, save our neck and ring, if we have any, so we can quickly rewear them
	var/obj/item/stored_neck = wear_neck
	var/obj/item/stored_ring = wear_ring

	regenerate_icons()
	icon = null
	var/oldinv = invisibility
	invisibility = INVISIBILITY_MAXIMUM
	cmode = FALSE
	if(client)
		SSdroning.play_area_sound(get_area(src), client)

	var/mob/living/carbon/human/species/wildshape/beast = new shapepath(loc) //We crate a new mob for the wildshaping player to inhabit

	beast.set_patron(get_true_patron())
	beast.set_gender(gender)
	beast.regenerate_icons()
	beast.stored_mob = src
	beast.cmode_music = 'sound/music/cmode/garrison/combat_warden.ogg'
	if (beast.dna.species?.gibs_on_shapeshift)
		playsound(beast.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 200, FALSE, 3)
		beast.spawn_gibs(FALSE)

	playsound(beast.loc, 'sound/body/shapeshift-start.ogg', 100, FALSE, 3)
	forceMove(beast)

	if (stored_neck)
		transferItemToLoc(stored_neck, beast, force = TRUE)

	// re-equip our stored neck and ring items, if we have them
	if (stored_ring)
		beast.equip_to_slot_if_possible(stored_ring, SLOT_RING) // have to do this because we can wear psycrosses as rings even though we shouldn't be able to

	if (stored_neck)
		beast.equip_to_slot_if_possible(stored_neck, SLOT_NECK)

	beast.after_creation()
	beast.stored_language = new
	beast.stored_language.copy_known_languages_from(src)
	beast.stored_skills = ensure_skills().known_skills.Copy()
	beast.stored_experience = ensure_skills().skill_experience.Copy()
	beast.stored_spells = mind.spell_list.Copy()
	beast.voice_color = voice_color
	beast.cmode_music_override = cmode_music_override
	beast.cmode_music_override_name = cmode_music_override_name

	transfer_wounds_to(beast)

	beast.adjustBruteLoss(getBruteLoss())
	beast.adjustFireLoss(getFireLoss())
	beast.adjustOxyLoss(getOxyLoss())
	beast.set_nutrition(nutrition)
	beast.set_hydration(hydration)

	adjustBruteLoss(-getBruteLoss())
	adjustFireLoss(-getFireLoss())
	adjustOxyLoss(-getOxyLoss())

	beast.set_blood_volume(blood_volume)
	beast.bleed_rate = bleed_rate
	beast.bleedsuppress = bleedsuppress

	bleed_rate = 0
	bleedsuppress = TRUE

	mind.transfer_to(beast)
	var/datum/skill_holder/beast_skills = beast.ensure_skills()
	beast_skills.known_skills = list()
	beast_skills.skill_experience = list()
	beast.grant_language(/datum/language/beast)
	beast.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	beast.update_a_intents()

	ADD_TRAIT(src, TRAIT_NOSLEEP, TRAIT_GENERIC) //If we don't do this, the original body will fall asleep and snore on us

	invisibility = oldinv

	beast.gain_inherent_skills()

	// Share devotion bar: beast form inherits the human's current devotion amount.
	if(devotion && beast.devotion)
		beast.devotion.max_devotion = devotion.max_devotion
		beast.devotion.devotion = devotion.devotion
		beast.devotion.update_devotion(0)

/mob/living/carbon/human/proc/wildshape_untransform(dead,gibbed)
	if(!stored_mob)
		return
	if(!mind)
		log_runtime("NO MIND ON [name] WHEN UNTRANSFORMING")
	Paralyze(1, ignore_canstun = TRUE)

	// as before, save our worn stuff and prepare to move it back to the mob
	var/obj/item/stored_neck = wear_neck
	var/obj/item/stored_ring = wear_ring
	for(var/obj/item/worn_item in src)
		dropItemToGround(worn_item)
	icon = null
	invisibility = INVISIBILITY_MAXIMUM

	var/mob/living/carbon/human/original_body = stored_mob
	stored_mob = null

	REMOVE_TRAIT(original_body, TRAIT_NOSLEEP, TRAIT_GENERIC)

	// re-equip our stored neck and ring items, if we have them
	if (stored_ring)
		original_body.equip_to_slot_if_possible(stored_ring, SLOT_RING) // have to do this because we can wear psycrosses as rings even though we shouldn't be able to

	if (stored_neck)
		original_body.equip_to_slot_if_possible(stored_neck, SLOT_NECK)

	if(dead)
		original_body.death()

	transfer_wounds_to(original_body)

	original_body.adjustBruteLoss(getBruteLoss())
	original_body.adjustFireLoss(getFireLoss())
	if(!HAS_TRAIT(original_body, TRAIT_NOBREATH))
		original_body.adjustOxyLoss(getOxyLoss())
	original_body.set_nutrition(nutrition)
	original_body.set_hydration(hydration)

	adjustBruteLoss(-getBruteLoss())
	adjustFireLoss(-getFireLoss())
	adjustOxyLoss(-getOxyLoss())

	if(!HAS_TRAIT(original_body, TRAIT_BLOODLOSS_IMMUNE))
		original_body.set_blood_volume(blood_volume)
		original_body.bleed_rate = bleed_rate
	original_body.bleedsuppress = bleedsuppress

	original_body.forceMove(get_turf(src))
	mind.transfer_to(original_body)

	var/mob/living/carbon/human/species/wildshape/beast = src
	original_body.copy_known_languages_from(beast.stored_language)
	var/datum/skill_holder/restored_skills = original_body.ensure_skills()
	if(beast.stored_skills)
		restored_skills.known_skills = beast.stored_skills.Copy()
	if(beast.stored_experience)
		restored_skills.skill_experience = beast.stored_experience.Copy()
	playsound(original_body.loc, 'sound/body/shapeshift-end.ogg', 100, FALSE, 3)

	//Compares the list of spells we had before transformation with those we do now. If there are any that don't match, we remove them
	for(var/obj/effect/proc_holder/spell/self/originspell in beast.stored_spells)
		for(var/obj/effect/proc_holder/spell/self/wildspell in original_body.mind.spell_list)
			if(wildspell != originspell)
				original_body.RemoveSpell(wildspell)

	original_body.regenerate_icons()
	to_chat(original_body, span_userdanger("I return to my old form."))

	if(dead) // The body died before the infection was back in it, so nothing has told the Briar yet
		var/datum/wound/black_briar/chest/briar_root = get_briar_root(original_body)
		briar_root?.on_host_death(original_body, gibbed)

	// Share devotion bar: return beast form's current devotion amount to human form.
	if(devotion && original_body.devotion)
		original_body.devotion.devotion = clamp(devotion.devotion, 0, original_body.devotion.max_devotion)
		original_body.devotion.update_devotion(0)

	qdel(src)
