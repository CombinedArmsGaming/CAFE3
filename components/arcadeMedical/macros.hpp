#include "../../macros.hpp"
#include "../../downtime_macros.hpp"

#define ENABLE_ARCADE_MEDICAL
#define ENABLE_DAMAGE_DEBUG
#define ENABLE_UNIT_ARMOUR  // Comment-out or delete this line to ignore armour for arcade damage.  This will use a different damage model.

#define MACRO_ENUM_DAMAGE_UNKNOWN                               0
#define MACRO_ENUM_DAMAGE_BULLET                                1
#define MACRO_ENUM_DAMAGE_EXPLOSIVE                             2
#define MACRO_ENUM_DAMAGE_PHYSICS                               3
#define MACRO_ENUM_DAMAGE_COMBATAREA                            4
#define MACRO_ENUM_DAMAGE_CURATOR                               5

#define MACRO_GM_UNIT_DAMAGEMUL_HEADSHOT                        2 // Multiplier for the damage dealt by headshots
#define MACRO_GM_UNIT_DAMAGEMUL_BULLET                          1.9 // Multiplier for the damage units receive from bullet hits
#define MACRO_GM_UNIT_DAMAGEMUL_EXPLOSIVE                       4 // Multiplier for the damage units receive from explosions
#define MACRO_GM_UNIT_DAMAGEMUL_FALLDAMAGE                      1 // Multiplier for the damage units receive from falling
#define MACRO_GM_UNIT_DAMAGEMUL_ROADKILL                        1 // Multiplier for the damage units receive when getting hit/run over by vehicles

#define MACRO_GM_ENABLEVEHICLES                                 true // Whether or not vehicles should be enabled
#define MACRO_GM_VEH_RESPAWNDELAY                               1 // The default delay, in seconds, after a vehicle has been destroyed before it is respawned
#define MACRO_GM_VEH_DAMAGEMUL_BULLET                           1 // Multiplier for the damage vehicles receive from bullet hits
#define MACRO_GM_VEH_DAMAGEMUL_EXPLOSIVE                        1 // Multiplier for the damage vehicles receive from explosions
#define MACRO_GM_VEH_DAMAGEMUL_PHYSICS                          0.25 // Multiplier for the damage vehicles receive from colliding with eachother/the world

#define MACRO_UNIT_HEALTH_FALLDAMAGEHEIGHT                      3 // The height in meters beyond which units receive fall damage when jumping off of surfaces (assuming no initial velocity)

#define MACRO_GM_UNIT_MINDAMAGETHRESHOLD                        0.005
#define MACRO_GM_UNIT_INDIRECTDAMAGE_MAXDISTOFFSET              2
#define MACRO_GM_UNIT_INDIRECTDAMAGE_MAXREFERENCEDAMAGE         10
#define MACRO_GM_UNIT_WORLDDAMAGE_IMMUNEDURATION                2
#define MACRO_GM_UNIT_DAMAGERATIO_PROCESSEDTORAW                1 // Lower values lean damage towards arcade-y settings (more flat damage, less variation), higher numbers lean damage towards vanilla Arma 3 handling
#define MACRO_GM_UNIT_RAWDAMAGE_EXPONENT                        1.20 // Higher numbers make the raw damage curve more exponential (bigger calibers do far more damage than smaller ones), lower numbers flatten the curve (bigger calibers do similar damage to smaller ones)
#define MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT                      9 // Reference value for base damage that will be remapped to y=1 for the exponential curve

#define MACRO_GM_ITEM_ARMOUR_CAP                                21 // Calibrated to make the Carrier Special Rig the strongest piece of armour (warbelt mod btfo).
#define MACRO_GM_ITEM_ARMOUR_MIN                                0.2 // Calibrated to base armour value of a uniform ('normal cloth').

#define MACRO_GM_ARMOUR_FALLOFF_FACTOR                          0.5
#define MACRO_GM_ARMOUR_SCALING_BASE                            0.003
#define MACRO_GM_ARMOUR_NEGATION_COEFFICIENT                    5

// Versions of existing macro values to use when ENABLE_UNIT_ARMOUR is enabled.
#define MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT_ARMOUR               20
#define MACRO_GM_UNIT_RAWDAMAGE_EXPONENT_ARMOUR                 0.6
#define MACRO_GM_UNIT_DAMAGEMUL_BULLET_ARMOUR                   1.4

// These values are set by Arma 3 and should not be modified
#define MACRO_ENUM_CFG_ITEMTYPE_HEADGEAR                        605
#define MACRO_ENUM_CFG_ITEMTYPE_HMD                             616
#define MACRO_ENUM_CFG_ITEMTYPE_VEST                            701
#define MACRO_ENUM_CFG_ITEMTYPE_UNIFORM                         801
#define MACRO_ENUM_CFG_ITEMTYPE_BACKPACK                        901

#ifdef ENABLE_UNIT_ARMOUR

#define MACRO_GM_DAMAGEMUL_HEAD 0.1
#define MACRO_GM_DAMAGEMUL_BODY 0.07
#define MACRO_GM_DAMAGEMUL_LEGS 0.04
#define MACRO_GM_DAMAGEMUL_ARMS 0.04
#define MACRO_GM_DAMAGEMUL_HANDS 0.03

#else

#define MACRO_GM_DAMAGEMUL_HEAD 0.1
#define MACRO_GM_DAMAGEMUL_BODY 0.05
#define MACRO_GM_DAMAGEMUL_LEGS 0.04
#define MACRO_GM_DAMAGEMUL_ARMS 0.04
#define MACRO_GM_DAMAGEMUL_HANDS 0.03

#endif