// Tuning values for the Black Briar. Anything here is fair game for playtest changes.

// ---- Infection ----

/// Infection points needed to fill the chest. A host with 10 Willpower gains 12.5 a second on average, so 40 minutes.
#define BRIAR_INFECTION_MAX_CHEST 30000
/// Infection points needed to fill any other limb
#define BRIAR_INFECTION_MAX_LIMB (BRIAR_INFECTION_MAX_CHEST * 0.5)
/// Lowest infection roll per second, before Willpower is subtracted
#define BRIAR_INFECTION_ROLL_MIN 20
/// Highest infection roll per second, before Willpower is subtracted
#define BRIAR_INFECTION_ROLL_MAX 25

/// Fraction of infection where the Briar shows up on examination
#define BRIAR_THRESHOLD_DETECTABLE 0.15
/// Fraction of infection where stat loss, limb spread and blooming on death begin
#define BRIAR_THRESHOLD_MIDDLE 0.3
/// Fraction of infection where thorns sprout and the Briar becomes the host's patron
#define BRIAR_THRESHOLD_LATE 0.7
/// Fraction of infection where the host is paralyzed and dying
#define BRIAR_THRESHOLD_TERMINAL 1

/// Only skilled medics can find it
#define BRIAR_STAGE_HIDDEN 0
/// Visible on examination
#define BRIAR_STAGE_DETECTABLE 1
/// Death now blooms
#define BRIAR_STAGE_MIDDLE 2
/// The Briar takes over as patron
#define BRIAR_STAGE_LATE 3
/// Paralyzed and dying
#define BRIAR_STAGE_TERMINAL 4

/// How many limbs must catch up before the chest may enter the late or terminal stage
#define BRIAR_LIMBS_TO_ADVANCE 2
/// Percent chance for one unprotected contact to infect the limb that touched it
#define BRIAR_CONTACT_CHANCE 40
/// Lowest stab rating that keeps thorns out. Leather gloves and reinforced boots pass, cloth and plain boots do not.
#define BRIAR_CONTACT_PROTECTION DBLOCK_MEDIUM
/// Medicine skill needed to spot the hidden stage
#define BRIAR_MEDIC_SKILL SKILL_LEVEL_JOURNEYMAN

/// Pain from a fully infected chest
#define BRIAR_PAIN_CHEST 25
/// Pain from any other fully infected limb
#define BRIAR_PAIN_LIMB 8

// Percent chances below are rolled once per life tick, which is every two seconds

/// Chance to yawn or cough during the hidden stage
#define BRIAR_HIDDEN_TELL_CHANCE 0.5
/// Chance to cough from the detectable stage
#define BRIAR_COUGH_CHANCE 2
/// Chance to cough from the middle stage
#define BRIAR_COUGH_CHANCE_MIDDLE 6
/// Chance for a cough from the middle stage to become a fit
#define BRIAR_COUGH_FIT_CHANCE 12
/// Chance for a fit to knock held items loose
#define BRIAR_COUGH_DROP_CHANCE 25
/// Chance to spread to a clean limb from the middle stage
#define BRIAR_SPREAD_CHANCE 3
/// Shortest time between two spreads
#define BRIAR_SPREAD_COOLDOWN (3 MINUTES)
/// Chance to scream in the terminal stage
#define BRIAR_TERMINAL_SCREAM_CHANCE 15
/// Chance to die in the terminal stage. Leaves a little under two minutes on average.
#define BRIAR_TERMINAL_DEATH_CHANCE 2

// ---- Treatment ----

/// How long a Pestran or Dendorite healing miracle pauses the infection
#define BRIAR_PAUSE_MIRACLE (5 MINUTES)
/// How long WEEP pauses the infection
#define BRIAR_PAUSE_WEEP (10 MINUTES)
/// Fraction of infection a healing miracle pushes back, or adds when Malum's clergy cast it
#define BRIAR_MIRACLE_SHIFT 0.05
/// Blood the Absolver loses each time WEEP pauses the infection
#define BRIAR_WEEP_BLOOD 100
/// Units of cure that make up one dose, which is a whole vial
#define BRIAR_CURE_DOSE 30
/// Fraction of infection left after the first dose of cure on a late or terminal host
#define BRIAR_CURE_LATE_REMAINDER 0.69
/// Percent chance for a patch of thorns to drop a rosa when cut down
#define BRIAR_THORN_ROSA_CHANCE 15
/// Rosas dropped by a heart when cut down
#define BRIAR_HEART_ROSAS 2
/// How long it takes to trim the thorns off a rosa
#define BRIAR_TRIM_TIME (3 SECONDS)

// ---- Hearts and thorns ----

/// Integrity of a heart
#define BRIAR_HEART_INTEGRITY 300
/// Integrity of a patch of thorns
#define BRIAR_THORN_INTEGRITY 60
/// Heart age where growth goes from slow to medium
#define BRIAR_HEART_AGE_MEDIUM (15 MINUTES)
/// Heart age where growth goes from medium to fast
#define BRIAR_HEART_AGE_FAST (30 MINUTES)
/// New thorns per minute from a young heart
#define BRIAR_GROWTH_SLOW 1
/// New thorns per minute from a maturing heart
#define BRIAR_GROWTH_MEDIUM 2
/// New thorns per minute from an old heart
#define BRIAR_GROWTH_FAST 4
/// Patches a heart may check for open ground each time it wants to grow one thorn
#define BRIAR_GROWTH_ATTEMPTS 20
/// Thorns the random event starts with
#define BRIAR_EVENT_THORNS 4
/// How long a dead host lies there before the heart bursts out
#define BRIAR_BLOOM_DELAY (4 SECONDS)
/// How long a bloomed heart waits before it starts to age and grow, so the town has time to respond
#define BRIAR_BLOOM_DORMANCY (10 MINUTES)
/// Most thorns every heart combined may grow in one subsystem fire
#define BRIAR_GROWTH_BUDGET 20

/// Newly infected players within BRIAR_ALERT_WINDOW that alert the admins
#define BRIAR_ALERT_INFECTIONS 3
/// How long an infection counts toward the admin alert, and the shortest time between two alerts
#define BRIAR_ALERT_WINDOW (10 MINUTES)
/// Thorns in town that trigger the first warning
#define BRIAR_WARNING_ROOTED 50
/// Thorns in town that trigger the second warning
#define BRIAR_WARNING_OVERRUN 150
