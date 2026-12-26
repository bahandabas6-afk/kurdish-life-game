#include "KurdishLifeVehiclePawn.h"
#include "Camera/CameraComponent.h"
#include "GameFramework/SpringArmComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AKurdishLifeVehiclePawn::AKurdishLifeVehiclePawn()
{
    PrimaryActorTick.bCanEverTick = true;
    CarBody=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("CarBody"));
    SetRootComponent(CarBody);
    static ConstructorHelpers::FObjectFinder<UStaticMesh> Mesh(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if(Mesh.Succeeded()) CarBody->SetStaticMesh(Mesh.Object);
    CarBody->SetRelativeScale3D(FVector(2.1f,1.0f,0.55f));
    CarBody->SetSimulatePhysics(false);
    // Swept actor movement needs query collision; keep the placeholder body blocking.
    CarBody->SetCollisionProfileName(TEXT("BlockAll"));
    CarBody->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    CarBody->SetGenerateOverlapEvents(false);
    CameraBoom=CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength=650.0f;
    CameraBoom->SetRelativeLocation(FVector(0,0,150));
    CameraBoom->bUsePawnControlRotation=true;
    FollowCamera=CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom,USpringArmComponent::SocketName);
    AutoPossessPlayer=EAutoReceiveInput::Disabled;
}
void AKurdishLifeVehiclePawn::SetupPlayerInputComponent(UInputComponent* Input)
{
    Super::SetupPlayerInputComponent(Input);
    Input->BindAxis("VehicleThrottle",this,&AKurdishLifeVehiclePawn::Throttle);
    Input->BindAxis("VehicleSteer",this,&AKurdishLifeVehiclePawn::Steer);
    Input->BindAxis("Turn",this,&AKurdishLifeVehiclePawn::TurnCamera);
    Input->BindAxis("LookUp",this,&AKurdishLifeVehiclePawn::LookUpCamera);
    Input->BindAction("VehicleBrake",IE_Pressed,this,&AKurdishLifeVehiclePawn::BrakePressed);
    Input->BindAction("VehicleBrake",IE_Released,this,&AKurdishLifeVehiclePawn::BrakeReleased);
}
void AKurdishLifeVehiclePawn::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    // Apply acceleration in units per second so handling is less dependent on frame rate.
    if (bBraking)
    {
        Speed = FMath::FInterpTo(Speed, 0.0f, DeltaSeconds, FMath::Max(0.0f, BrakeInterpSpeed));
    }
    else if (!FMath::IsNearlyZero(ThrottleInput))
    {
        const float Acceleration = FMath::Max(0.0f, ThrottleInput > 0.0f ? ForwardAcceleration : ReverseAcceleration);
        Speed += ThrottleInput * Acceleration * DeltaSeconds;
    }
    else
    {
        Speed = FMath::FInterpTo(Speed, 0.0f, DeltaSeconds, FMath::Max(0.0f, CoastingInterpSpeed));
    }

    Speed = FMath::Clamp(Speed, -FMath::Max(0.0f, MaxReverseSpeed), FMath::Max(0.0f, MaxForwardSpeed));

    const float SpeedRatio = FMath::Clamp(FMath::Abs(Speed) / 500.0f, 0.0f, 1.0f);
    const float TravelDirection = FMath::Sign(Speed);
    const float SteeringRate = FMath::Max(0.0f, MaxSteeringRate);
    const FRotator SteeringDelta(0.0f, Steering * TravelDirection * SpeedRatio * SteeringRate * DeltaSeconds, 0.0f);

    // Sweep both the turn and translation so the placeholder cannot rotate its body through a wall.
    FHitResult RotationHit;
    AddActorLocalRotation(SteeringDelta, true, &RotationHit);

    FHitResult MovementHit;
    if (!RotationHit.IsValidBlockingHit())
    {
        AddActorLocalOffset(FVector(Speed * DeltaSeconds, 0.0f, 0.0f), true, &MovementHit);
    }

    if (RotationHit.IsValidBlockingHit() || MovementHit.IsValidBlockingHit())
    {
        Speed = 0.0f;
        ThrottleInput = 0.0f;
        bBlockedUntilThrottleRelease = true;
    }
}
void AKurdishLifeVehiclePawn::Throttle(float V)
{
    const float ClampedInput = FMath::Clamp(V, -1.0f, 1.0f);
    if (FMath::IsNearlyZero(ClampedInput))
    {
        bBlockedUntilThrottleRelease = false;
        ThrottleInput = 0.0f;
        return;
    }

    if (!bBlockedUntilThrottleRelease)
    {
        ThrottleInput = ClampedInput;
    }
}
void AKurdishLifeVehiclePawn::Steer(float V)
{
    Steering = FMath::Clamp(V, -1.0f, 1.0f);
}
void AKurdishLifeVehiclePawn::TurnCamera(float V)
{
    AddControllerYawInput(V);
}
void AKurdishLifeVehiclePawn::LookUpCamera(float V)
{
    AddControllerPitchInput(V);
}
void AKurdishLifeVehiclePawn::BrakePressed(){bBraking=true;}
void AKurdishLifeVehiclePawn::BrakeReleased(){bBraking=false;}

void AKurdishLifeVehiclePawn::UnPossessed()
{
    Super::UnPossessed();

    // Do not let stale input keep moving the placeholder vehicle after control is removed.
    ThrottleInput = 0.0f;
    Steering = 0.0f;
    bBraking = false;
    Speed = 0.0f;
    bBlockedUntilThrottleRelease = false;
}
