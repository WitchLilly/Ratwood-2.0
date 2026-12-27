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

// ---- Treatment ----

/// How long a Pestran or Dendorite healing miracle pauses the infection
#define BRIAR_PAUSE_MIRACLE (5 MINUTES)
/// How long WEEP pauses the infection
#define BRIAR_PAUSE_WEEP (10 MINUTES)
/// Fraction of infection a healing miracle pushes back, or adds when Malum's clergy cast it
#define BRIAR_MIRACLE_SHIFT 0.05
/// Fraction of infection left after the first dose of cure on a late or terminal host
#define BRIAR_CURE_LATE_REMAINDER 0.69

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
/// Most thorns every heart combined may grow in one subsystem fire
#define BRIAR_GROWTH_BUDGET 20

/// Thorns in town that trigger the first warning
#define BRIAR_WARNING_ROOTED 50
/// Thorns in town that trigger the second warning
#define BRIAR_WARNING_OVERRUN 150
