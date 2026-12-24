//=========================================================================
//Copyright LizardOfOz.
//
//Credits:
//  LizardOfOz - Programming, game design, promotional material and overall development. The original VSH Plugin from 2010.
//  Maxxy - Saxton Hale's model imitating Jungle Inferno SFM; Custom animations and promotional material.
//  Velly - VFX, animations scripting, technical assistance.
//  JPRAS - Saxton model development assistance and feedback.
//  MegapiemanPHD - Saxton Hale and Gray Mann voice acting.
//  James McGuinn - Mercenaries voice acting for custom lines.
//  Yakibomb - give_tf_weapon script bundle (used for Hale's first-person hands model).
//  Phe - game design assistance.
//=========================================================================

AddListener("spawn", 0, function (player, params)
{
    if (IsRoundSetup())
        return;

    SetPropInt(player, "m_lifeState", LIFE_STATE.DEAD);
    if (player.GetTeam() != TF_TEAM_MERCS)
        player.ForceChangeTeam(TF_TEAM_MERCS, true);
});

AddListener("class_change", 0, function (player, params)
{
    local currentClass = GetPropInt(player, "m_PlayerClass.m_iClass");
    local desiredClass = params["class"];
    if (isRoundSetup)
    {
        // Prevent boss class switch suicide
        if (IsValidBoss(player))
        {
            if (IsPlayerAlive(player))
            {
                local state = GetPropInt(player, "m_Shared.m_nPlayerState");
                SetPropInt(player, "m_Shared.m_nPlayerState", -1);
                RunWithDelay2(this, 0, function()
                {
                    SetPropInt(player, "m_Shared.m_nPlayerState", state);
                });
            }
        }
        else // Fixes switching from spectator and selecting a class not letting you respawn immediately
            SetPropFloat(player, "m_flDeathTime", 0.0);
    }
    else
    {
        if (IsPlayerAlive(player))
        {
            // Prevent class switch suicide
            local state = GetPropInt(player, "m_Shared.m_nPlayerState");
            SetPropInt(player, "m_Shared.m_nPlayerState", -1);
            RunWithDelay2(this, 0, function()
            {
                SetPropInt(player, "m_Shared.m_nPlayerState", 0);
            });
        }
        else
        {
            // Block late spawns
            local observerTarget = GetPropEntity(player, "m_hObserverTarget");
            if (observerTarget && observerTarget.GetClassname() == "info_observer_point")
                SetPropInt(player, "m_iObserverMode", 5); // OBS_MODE_CHASE
            SetPropBool(player, "m_bAllowInstantSpawn", false);
            SetPropFloat(player, "m_flDeathTime", 1.0);
        }
    }
});

AddListener("team_change", 0, function (player, params)
{
    if (IsBoss(player))
    {
        if (params.team != TF_TEAM_BOSS)
            RunWithDelay("SwitchPlayerTeam(activator, TF_TEAM_BOSS)", player, 0);
    }
    else
    {
        if (params.team == TF_TEAM_BOSS)
            RunWithDelay("SwitchPlayerTeam(activator, TF_TEAM_MERCS)", player, 0);
        else if (params.team == TF_TEAM_MERCS)
        {
            if ((isRoundSetup || IsNotValidRound()) && player.GetTeam() == TF_TEAM_SPECTATOR && GetPropInt(player, "m_Shared.m_iDesiredPlayerClass") > TF_CLASS_UNDEFINED)
                RunWithDelay("activator.ForceRespawn()", player, 0.01);
        }
        else if (params.team == TF_TEAM_SPECTATOR)
        {
            if (params.silent)
            {
                local name = GetPropString(player, "m_szNetname");
                Say(null, "Player '"+name+"' was moved to spectators for some reason. Moving them back.", false);
                RunWithDelay("SwitchPlayerTeam(activator, TF_TEAM_MERCS)", player, 0);
            }
        }
    }
});

AddListener("tick_frame", 0, function()
{
    local pdFlag = FindByClassname(null, "item_teamflag");
    if (pdFlag != null)
        pdFlag.Kill();
});