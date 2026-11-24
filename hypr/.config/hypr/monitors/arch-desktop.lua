-- arch-desktop: Dell links, LG rechts daneben, beide mit VRR.
-- Der LG wird nur bei Bedarf gebraucht: SUPER + P schaltet ihn ab/an.
return {
    -- Dell G2724D: 1440p, 165 Hz, 10-bit-Panel
    {
        output   = "desc:Dell Inc. DELL G2724D 5FKZ5Y3",
        mode     = "2560x1440@165",
        position = "0x0",
        scale    = 1.0,
        vrr      = 1,
        bitdepth = 10,
    },

    -- LG UltraFine: 4K, 60 Hz, Skalierung 1.5 → logisch 2560x1440
    {
        output   = "desc:LG Electronics LG ULTRAFINE 211MADHQ5186",
        mode     = "3840x2160@60",
        position = "2560x0", -- direkt rechts vom Dell (2560 px breit bei Skalierung 1)
        scale    = 1.5,
        vrr      = 1,
        optional = true,
        label    = "LG UltraFine",
    },
}
