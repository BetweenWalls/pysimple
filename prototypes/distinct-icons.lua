--- distinct-icons.lua

local debug_errors = false

local recipes = {
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/laboratory-grown-brain.png", scale=0.16, shift={8,8}, draw_background=true}}, names={"art-vrauks", "art-auog", "art-cottongut", "art-ulric", "art-arqad", "art-korlex", "art-mukmoux", "art-phagnot", "art-arthurian", "art-scrondrix", "art-dingrits", "art-phadai", "art-kmauts", "art-phadai", "art-simik", "art-vonix", "art-xenos", "art-zipir", "art-trits", "art-xyhiphoe", "art-dhilmos"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/cage.png", scale=0.2, shift={8,8}, draw_background=true}}, names={"uncaged-vrauks", "uncaged-auog", "uncaged-ulric", "uncaged-korlex", "uncaged-mukmoux", "uncaged-phagnot", "uncaged-arthurian", "uncaged-scrondrix", "uncaged-dingrits", "uncaged-kmauts", "uncaged-phadai", "uncaged-simik", "uncaged-zungror", "uncaged-xeno"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-bioreserve.png", numbered=true, names={"bioreserve-super-1", "bioreserve-super-2", "bioreserve-super-3", "bioreserve-super-4", "bioreserve-super-5", "bioreserve-super-6", "bioreserve-super-7"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-ralesia.png", numbered=true, names={"ralesia-super-1", "ralesia-super-2", "ralesia-super-3", "ralesia-super-4", "ralesia-super-5", "ralesia-super-6", "ralesia-super-7", "ralesia-super-8", "ralesia-super-9", "ralesia-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-tuuphra.png", numbered=true, names={"tuuphra-super-1", "tuuphra-super-2", "tuuphra-super-3", "tuuphra-super-4", "tuuphra-super-5", "tuuphra-super-6", "tuuphra-super-7", "tuuphra-super-8", "tuuphra-super-9", "tuuphra-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-kicalk.png", numbered=true, names={"kicalk-super-1", "kicalk-super-2", "kicalk-super-3", "kicalk-super-4", "kicalk-super-5", "kicalk-super-6", "kicalk-super-7", "kicalk-super-8", "kicalk-super-9", "kicalk-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-rennea.png", numbered=true, names={"rennea-super-1", "rennea-super-2", "rennea-super-3", "rennea-super-4", "rennea-super-5", "rennea-super-6", "rennea-super-7", "rennea-super-8", "rennea-super-9", "rennea-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-yotoi.png", numbered=true, names={"yotoi-super-1", "yotoi-super-2", "yotoi-super-3", "yotoi-super-4", "yotoi-super-5", "yotoi-super-6", "yotoi-super-7", "yotoi-super-8", "yotoi-super-9", "yotoi-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-yotoi-fruit.png", numbered=true, names={"yotoi-fruit-super-1", "yotoi-fruit-super-2", "yotoi-fruit-super-3", "yotoi-fruit-super-4", "yotoi-fruit-super-5", "yotoi-fruit-super-6", "yotoi-fruit-super-7", "yotoi-fruit-super-8", "yotoi-fruit-super-9", "yotoi-fruit-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-grod.png", numbered=true, names={"grod-super-1", "grod-super-2", "grod-super-3", "grod-super-4", "grod-super-5", "grod-super-6", "grod-super-7", "grod-super-8", "grod-super-9", "grod-super-10"}},
    {icon="__pyalienlifegraphics__/graphics/icons/replicator-cadaveric-arum.png", numbered=true, names={"arum-super-1", "arum-super-2", "arum-super-3", "arum-super-4", "arum-super-5", "arum-super-6", "arum-super-7", "arum-super-8", "arum-super-9", "arum-super-10"}},
    {icon="__pyalternativeenergygraphics__/graphics/icons/replicator-mova.png", numbered=true, names={"mova-super-1", "mova-super-2", "mova-super-3", "mova-super-4", "mova-super-5", "mova-super-6", "mova-super-7", "mova-super-8", "mova-super-9", "mova-super-10"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/cadaveric-arum.png"}, {icon="__pyalienlifegraphics__/graphics/icons/cadaveric-arum-codex.png", scale=0.27, shift={-9,-9}, draw_background=true, floating=true}}, names={"cadaveric-arum-sample"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/guar.png"}, {icon="__pyalienlifegraphics__/graphics/icons/ralesia-codex.png", scale=0.27, shift={-9,-9}, draw_background=true, floating=true}}, names={"guar-sample"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"auog-recharge-00", "auog-recharge-0", "auog-recharge"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}, {icon="__pycoalprocessinggraphics__/graphics/icons/gui/turd.png", icon_size=40, scale=0.375, shift={10,-10}, floating=true}}, names={"auog-recharge-glowing-mushroom-mk01"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/dingrits.png"}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"dingrit-recharge", "dingrit-recharge-2"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/phadai.png"}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"phadai-recharge-1"}},
    {insert={{icon="__pyalienlifegraphics2__/graphics/icons/simik.png"}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"simik-recharge", "simik-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"auog-mk02-recharge"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"auog-mk03-recharge"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"auog-mk04-recharge"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}, {icon="__pycoalprocessinggraphics__/graphics/icons/gui/turd.png", icon_size=40, scale=0.375, shift={10,-10}, floating=true}}, names={"auog-recharge-glowing-mushroom-mk02"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}, {icon="__pycoalprocessinggraphics__/graphics/icons/gui/turd.png", icon_size=40, scale=0.375, shift={10,-10}, floating=true}}, names={"auog-recharge-glowing-mushroom-mk03"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/auog.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}, {icon="__pycoalprocessinggraphics__/graphics/icons/gui/turd.png", icon_size=40, scale=0.375, shift={10,-10}, floating=true}}, names={"auog-recharge-glowing-mushroom-mk04"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/ulric.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"ulric-recharge-mk02"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/ulric.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"ulric-recharge-mk03"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/ulric.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"ulric-recharge-mk04"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/dingrits.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"dingrit-mk02-recharge", "dingrit-mk02-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/dingrits.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"dingrit-mk03-recharge", "dingrit-mk03-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/dingrits.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"dingrit-mk04-recharge", "dingrit-mk04-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics2__/graphics/icons/simik.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"simik-mk02-recharge", "simik-mk02-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics2__/graphics/icons/simik.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"simik-mk03-recharge", "simik-mk03-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics2__/graphics/icons/simik.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/pyphoon-bay.png", scale=0.25, shift={-9,-9}, draw_background=true}}, names={"simik-mk04-recharge", "simik-mk04-recharge-2"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/phagnot-pup.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}}, names={"phagnot-mk02-breeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/phagnot-pup.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}}, names={"phagnot-mk03-breeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/phagnot-pup.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}}, names={"phagnot-mk04-breeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}}, names={"ulric-mk02-dna-sample"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}}, names={"ulric-mk03-dna-sample"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}}, names={"ulric-mk04-dna-sample"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/energy-drink.png", scale=0.25, shift={2,7}, draw_background=true}}, names={"ulric-mk02-dna-sample-02"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/energy-drink.png", scale=0.25, shift={2,7}, draw_background=true}}, names={"ulric-mk03-dna-sample-02"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/energy-drink.png", scale=0.25, shift={2,7}, draw_background=true}}, names={"ulric-mk04-dna-sample-02"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/cadaveric-arum-mk02-seed-juice.png"}}, names={"cadaveric-arum-mk02-seeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/cadaveric-arum-mk03-seed-juice.png"}}, names={"cadaveric-arum-mk03-seeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/cadaveric-arum-mk04-seed-juice.png"}}, names={"cadaveric-arum-mk04-seeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}, names={"grod-seeds-mk02-breeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}, names={"grod-seeds-mk03-breeder"}},
    {icons={{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}, names={"grod-seeds-mk04-breeder"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/mip/rennea-manure-01.png", scale=0.3, shift={-5,5}}}, names={"abraded-rennea-seed-filtering-mk02", "abraded-rennea-seed-filtering-mk03", "abraded-rennea-seed-filtering-mk04"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/gh.png", scale=0.25, shift={8,-8}, draw_background=true}}, keep=true, names={
        "vrauks-improved-2", "vrauks-improved-4", "vrauks-improved-6", "vrauks-improved-8", "vrauks-improved-10",
        "ulric-improved-2", "ulric-improved-4", "ulric-improved-6", "ulric-improved-8", "ulric-improved-10", "ulric-improved-12", "ulric-improved-14",
        "arqad-improve-2", "arqad-improve-4", "arqad-improve-6", "arqad-improve-8",
        "korlex-improved-2", "korlex-improved-4", "korlex-improved-6", "korlex-improved-8", "korlex-improved-10", "korlex-improved-12", "korlex-improved-14",
        "mukmoux-improved-2", "mukmoux-improved-4", "mukmoux-improved-6", "mukmoux-improved-8", "mukmoux-improved-10", "mukmoux-improved-12", "mukmoux-improved-14",
        "phagnot-improved-2", "phagnot-improved-4", "phagnot-improved-6", "phagnot-improved-8", "phagnot-improved-10", "phagnot-improved-12",
        "dingrits-improved-2", "dingrits-improved-4", "dingrits-improved-6", "dingrits-improved-8", "dingrits-improved-10", "dingrits-improved-12",
        "kmauts-improved-2", "kmauts-improved-4", "kmauts-improved-6", "kmauts-improved-8", "kmauts-improved-10",
        "caged-phadai-2", "caged-phadai-4", "caged-phadai-6", "caged-phadai-8", "caged-phadai-10", "caged-phadai-12", "caged-phadai-14",
        "simik-improved-2", "simik-improved-4", "simik-improved-6", "simik-improved-8", "simik-improved-10", "simik-improved-12", "simik-improved-14",
        "vonix-improved-2", "vonix-improved-4", "vonix-improved-6", "vonix-improved-8", "vonix-improved-10", "vonix-improved-12",
        "zungror-improved-2", "zungror-improved-4", "zungror-improved-6", "zungror-improved-8", "zungror-improved-10", "zungror-improved-12",
        "xeno-improved-2", "xeno-improved-4", "xeno-improved-6", "xeno-improved-8", "xeno-improved-10",
        "zipir-improved-2", "zipir-improved-4", "zipir-improved-6", "zipir-improved-8", "zipir-improved-10", "zipir-improved-12",
        "xyhiphoe-improve-2", "xyhiphoe-improve-4", "xyhiphoe-improve-6", "xyhiphoe-improve-8",
        "trits-improved-2", "trits-improved-4", "trits-improved-6", "trits-improved-8", "trits-improved-10", "trits-improved-12", "trits-improved-14",
        "dhilmos-inproved-2", "dhilmos-inproved-4", "dhilmos-inproved-6", "dhilmos-inproved-8",
        "numal-improved-2", "numal-improved-4", "numal-improved-6", "numal-improved-8",
    }},
    {replace=3, replacement={icon="__pyalienlifegraphics3__/graphics/icons/arqad-egg.png", scale=0.25, shift={-7.5,-7.5}}, names={"arqad-mk02-breeding", "arqad-mk03-breeding", "arqad-mk04-breeding"}},
    {replace=2, replacement={icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, names={"vrauks-mk02-cocoon", "vrauks-mk02-breeder", "arqad-mk02-breeding", "arqad-mk02-incubating", "xyhiphoe-cub-mk02-breeder", "xyhiphoe-mk02-breeder", "fish-egg-mk02-breeder", "sea-sponge-sprouts-mk02-breeder", "sea-sponge-mk02-breeder", "wood-seeds-mk02-breeder", "moondrop-mk02-breeder", "ralesia-mk02-breeder", "kicalk-mk02-breeder", "rennea-mk02-dingrit-pup-digestion", "abraded-rennea-seed-filtering-mk02", "navens-mk02-breeder"}},
    {replace=2, replacement={icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, names={"vrauks-mk03-cocoon", "vrauks-mk03-breeder", "arqad-mk03-breeding", "arqad-mk03-incubating", "xyhiphoe-cub-mk03-breeder", "xyhiphoe-mk03-breeder", "fish-egg-mk03-breeder", "sea-sponge-sprouts-mk03-breeder", "sea-sponge-mk03-breeder", "wood-seeds-mk03-breeder", "moondrop-mk03-breeder", "ralesia-mk03-breeder", "kicalk-mk03-breeder", "rennea-mk03-dingrit-pup-digestion", "abraded-rennea-seed-filtering-mk03", "navens-mk03-breeder"}},
    {replace=2, replacement={icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, names={"vrauks-mk04-cocoon", "vrauks-mk04-breeder", "arqad-mk04-breeding", "arqad-mk04-incubating", "xyhiphoe-cub-mk04-breeder", "xyhiphoe-mk04-breeder", "fish-egg-mk04-breeder", "sea-sponge-sprouts-mk04-breeder", "sea-sponge-mk04-breeder", "wood-seeds-mk04-breeder", "moondrop-mk04-breeder", "ralesia-mk04-breeder", "kicalk-mk04-breeder", "rennea-mk04-dingrit-pup-digestion", "abraded-rennea-seed-filtering-mk04", "navens-mk04-breeder"}},
    {replace=1, replacement={icon="__pyalienlifegraphics__/graphics/icons/sea-sponge-sprouts.png"}, names={"sea-sponge-sprouts-flagellum", "sea-sponge-sprouts-2-flagellum", "sea-sponge-sprouts-3-flagellum", "sea-sponge-sprouts-4-flagellum"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}}, names={"sea-sponge-sprouts-2"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}}, names={"sea-sponge-sprouts-3"}},
    {insert={{icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}}, names={"sea-sponge-sprouts-4"}},
    {numbered=true, names={"sea-sponge-sprouts", "sea-sponge-sprouts-2", "sea-sponge-sprouts-3", "sea-sponge-sprouts-4"}},
    {numbered=true, names={"sea-sponge-sprouts-flagellum", "sea-sponge-sprouts-2-flagellum", "sea-sponge-sprouts-3-flagellum", "sea-sponge-sprouts-4-flagellum"}},
}

local kinds = {"item", "module"}

if settings.startup["pysimple-graphics"].value then
    for _,info in pairs(recipes) do
        local skip = info.skip or 0
        for i,name in pairs(info.names) do
            local recipe = data.raw.recipe[name]
            if recipe then
                if info.icon then
                    recipe.icons = {{icon=info.icon}}
                elseif recipe.icon then
                    recipe.icons = {{icon=recipe.icon, icon_size=recipe.icon_size}}
                elseif not recipe.icons then
                    if recipe.results and #recipe.results > 0 then
                        local thing
                        for _,result in pairs (recipe.results) do
                            if not thing then thing = result.name end
                            if recipe.main_product and recipe.main_product == result.name then
                                thing = result.name
                            end
                        end
                        if thing then
                            local prod
                            for _,kind in pairs(kinds) do
                                if data.raw[kind][thing] then
                                    prod = data.raw[kind][thing]
                                    break
                                end
                            end
                            if prod and prod.icons then
                                if info.keep and #prod.icons > 1 then
                                    recipe.icons = {prod.icons[1], prod.icons[2]}
                                else
                                    recipe.icons = {{icon=prod.icons[1].icon, icon_size=prod.icons[1].icon_size}}
                                end
                            elseif prod and prod.icon then
                                recipe.icons = {{icon=prod.icon, icon_size=prod.icon_size}}
                            end
                        end
                    end
                end
                if recipe.icons then
                    if info.insert then
                        for j,_ in pairs(info.insert) do
                            table.insert(recipe.icons, info.insert[j])
                        end
                    end
                    if info.icons then
                        recipe.icons = info.icons
                    end
                    if info.replace then
                        if #recipe.icons > 1 then
                            recipe.icons[info.replace] = info.replacement
                        end
                    end
                    if info.numbered then
                        if i+skip < 10 then
                            table.insert(recipe.icons, {icon="__pyalienlifegraphics__/graphics/icons/"..tostring(i+skip)..".png", scale=0.25, shift={8,8}})
                        elseif i+skip == 10 then
                            table.insert(recipe.icons, {icon="__pyalienlifegraphics__/graphics/icons/1.png", scale=0.25, shift={1,8}})
                            table.insert(recipe.icons, {icon="__pyalienlifegraphics__/graphics/icons/0.png", scale=0.25, shift={8,8}})
                        end
                    end
                elseif debug_errors then
                    error("missing icon list: "..name)
                end
            elseif debug_errors then
                error("invalid recipe name: "..name)
            end
        end
    end
end
if data.raw.item["ulric-mk02-dna-sample"] then
    data.raw.item["ulric-mk02-dna-sample"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}}
    data.raw.item["ulric-mk03-dna-sample"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}}
    data.raw.item["ulric-mk04-dna-sample"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/syringe.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}}
end
if data.raw.item["abraded-rennea-seeds-mk02"] then
    data.raw.item["abraded-rennea-seeds-mk02"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/rennea-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/mip/rennea-manure-01.png", scale=0.3, shift={-5,5}}}
    data.raw.item["abraded-rennea-seeds-mk03"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/rennea-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/mip/rennea-manure-01.png", scale=0.3, shift={-5,5}}}
    data.raw.item["abraded-rennea-seeds-mk04"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/rennea-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/mip/rennea-manure-01.png", scale=0.3, shift={-5,5}}}
end
if data.raw.item["grod-seeds-pod-mk02"] then
    data.raw.item["grod-seeds-pod-mk02"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk02.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}
    data.raw.item["grod-seeds-pod-mk03"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk03.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}
    data.raw.item["grod-seeds-pod-mk04"].icons = {{icon="__pyalienlifegraphics__/graphics/icons/grod-seeds.png"}, {icon="__pyalienlifegraphics__/graphics/icons/over-mk04.png", scale=0.5}, {icon="__pyalienlifegraphics__/graphics/icons/grod.png", scale=0.3, shift={-5,5}}}
end

