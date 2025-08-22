using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Devices/CreativeAnimation }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/Characters }

# See https://dev.epicgames.com/documentation/en-us/uefn/create-your-own-device-in-verse for how to create a verse device.

# A Verse-authored creative device that can be placed in a level
creature_games := class(creative_device):
    #button that activates the Dirt Bike
    @editable
    Button : button_device = button_device{}
    #Dirt Bike
    @editable
    FunBike : vehicle_spawner_dirtbike_device = vehicle_spawner_dirtbike_device{}
    #Explosive device
    @editable
    Explosive : explosive_device = explosive_device{}
    #Floating Barrels
    @editable Prop : creative_prop = creative_prop{}
    @editable PropTwo: creative_prop = creative_prop{}
    @editable PropThree: creative_prop = creative_prop{}
    @editable PropFive : creative_prop = creative_prop{}
    #Game ending
    @editable
    Button_end : button_device = button_device{}
    @editable
    EndGame : end_game_device = end_game_device{}
    #Poison trap
    @editable
    DamagePerTick : float = 10.0
 
    @editable
    DamageInterval : float = 0.5
 
    @editable
    TrapVolume : volume_device = volume_device{}
    var ActiveDamage : logic = false
 

    # Runs when the device is started in a running game
    OnBegin<override>()<suspends>:void=
        #Button that ends the game
        Button_end.InteractedWithEvent.Subscribe(OnButtonPressed)
        TrapVolume.AgentEntersEvent.Subscribe(OnAgentEnters)
        TrapVolume.AgentExitsEvent.Subscribe(OnAgentExits)
 
        loop:
            # Move up 500 units in Z over 1 second
            UpResult := Explosive.MoveTo(Explosive.GetTransform().Translation + vector3{Z := 500.0}, Explosive.GetTransform().Rotation, 1.0)
            if (UpResult = move_to_result.DestinationReached):
                Sleep(1.0)
            # Move back down to original position over 1 second
            DownResult := Explosive.MoveTo(Explosive.GetTransform().Translation + vector3{Z := -500.0}, Explosive.GetTransform().Rotation, 1.0)
            if (DownResult = move_to_result.DestinationReached):
                Sleep(1.0)

            if(AC := Prop.GetAnimationController[])
            {
                Keyframe := keyframe_delta{DeltaLocation:= vector3{Z:=500.0}, DeltaRotation := rotation{},Time := 1.0}
                AC.SetAnimation(array{Keyframe}, ?Mode := animation_mode.PingPong)
                AC.Play();
            }
            if(AC := PropTwo.GetAnimationController[])
            {
                Keyframe := keyframe_delta{DeltaLocation:= vector3{Z:=500.0}, DeltaRotation := rotation{},Time := 1.0}
                AC.SetAnimation(array{Keyframe}, ?Mode := animation_mode.PingPong)
                AC.Play();
            }
            if(AC := PropThree.GetAnimationController[])
            {
                Keyframe := keyframe_delta{DeltaLocation:= vector3{Z:=500.0}, DeltaRotation := rotation{},Time := 1.0}
                AC.SetAnimation(array{Keyframe}, ?Mode := animation_mode.PingPong)
                AC.Play();
            }
            if(AC := PropFive.GetAnimationController[])
            {
                Keyframe := keyframe_delta{DeltaLocation:= vector3{Z:=500.0}, DeltaRotation := rotation{},Time := 1.0}
                AC.SetAnimation(array{Keyframe}, ?Mode := animation_mode.PingPong)
                AC.Play();
            }
         Button.InteractedWithEvent.Subscribe(SpawnedDirtBike)
    
    SpawnedDirtBike(Agent:agent):void=
        (
            FunBike.Enable()
        )
    #when the button is pressed, the end game device ends the game
    OnButtonPressed(Agent:agent):void =
        EndGame.Activate(Agent)
    #Poisonous floor
    OnAgentEnters(Agent : agent):void =
        if (Character := Agent.GetFortCharacter[]):
            set ActiveDamage = true
            spawn{ApplyPoisonDamage(Character)}
     
    OnAgentExits(Agent : agent):void =
        set ActiveDamage = false
     
    ApplyPoisonDamage(Character : fort_character)<suspends>:void =
        loop:
            if (ActiveDamage = false):
                break
            Character.Damage(DamagePerTick)
            if (Character.GetHealth() <= 0.0):
                break
            Sleep(DamageInterval)
