#include "KurdishLifeProgressionComponent.h"

UKurdishLifeProgressionComponent::UKurdishLifeProgressionComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

bool UKurdishLifeProgressionComponent::CanAfford(int32 Amount) const
{
    return Amount > 0 && Money >= Amount;
}

bool UKurdishLifeProgressionComponent::SpendMoney(int32 Amount)
{
    if (Amount <= 0 || Money < Amount) return false;
    Money -= Amount;
    OnMoneyChanged.Broadcast(Money, -Amount);
    return true;
}

void UKurdishLifeProgressionComponent::AddMoney(int32 Amount)
{
    if (Amount <= 0) return;

    // Keep the wallet inside the int32 range and report only the amount actually credited.
    const int64 CurrentBalance = FMath::Clamp<int64>(static_cast<int64>(Money), 0, MAX_int32);
    const int64 NewBalance = FMath::Min<int64>(CurrentBalance + static_cast<int64>(Amount), MAX_int32);
    const int32 AppliedAmount = static_cast<int32>(NewBalance - CurrentBalance);

    if (Money == static_cast<int32>(NewBalance)) return;

    Money = static_cast<int32>(NewBalance);
    OnMoneyChanged.Broadcast(Money, AppliedAmount);
}

bool UKurdishLifeProgressionComponent::StartJob(const FString& JobName)
{
    const FString CleanJobName = JobName.TrimStartAndEnd();
    if (CleanJobName.IsEmpty() || !ActiveJob.IsEmpty()) return false;
    ActiveJob = CleanJobName;
    OnTaskUpdated.Broadcast(ActiveJob);
    return true;
}

bool UKurdishLifeProgressionComponent::FinishJob(int32 Payment)
{
    if (ActiveJob.IsEmpty() || Payment < 0) return false;
    const FString Finished = ActiveJob;
    ActiveJob.Empty();
    if (Payment > 0) AddMoney(Payment);
    OnTaskUpdated.Broadcast(FString::Printf(TEXT("Job complete: %s"), *Finished));
    return true;
}

bool UKurdishLifeProgressionComponent::AcceptMission(const FString& MissionName)
{
    const FString CleanMissionName = MissionName.TrimStartAndEnd();
    if (CleanMissionName.IsEmpty() || !ActiveMission.IsEmpty()) return false;
    ActiveMission = CleanMissionName;
    OnTaskUpdated.Broadcast(ActiveMission);
    return true;
}

bool UKurdishLifeProgressionComponent::CompleteMission(int32 Reward)
{
    if (ActiveMission.IsEmpty() || Reward < 0) return false;
    const FString Finished = ActiveMission;
    ActiveMission.Empty();
    if (Reward > 0) AddMoney(Reward);
    OnTaskUpdated.Broadcast(FString::Printf(TEXT("Mission complete: %s"), *Finished));
    return true;
}
