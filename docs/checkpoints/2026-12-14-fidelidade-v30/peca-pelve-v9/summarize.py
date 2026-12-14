#!/usr/bin/env python3
import json, os, glob, sys
OUT = os.path.expanduser(sys.argv[1] if len(sys.argv)>1 else "~/workspace/scratch/peca-pelve-v8-2026-12-14/out_v8")
for path in sorted(glob.glob(f"{OUT}/*.json")):
    d=json.load(open(path)); rs=d["rows"]
    if not rs or not rs[0].get("has_piece"):
        print(os.path.basename(path),"sem peca hidden",d["hidden"]); continue
    def mx(b): return max((r["male_disp_by_bone_mm"].get(b,-1) for r in rs),default=-1)
    seg=[abs(v) for r in rs for v in r["male_seg_dev_mm"].values()] or [0]
    leg=[abs(v) for r in rs for kk,v in r["male_seg_dev_mm"].items() if "thigh" in kk or "shin" in kk] or [0]
    spi=[abs(v) for r in rs for kk,v in r["male_seg_dev_mm"].items() if "spine" in kk] or [0]
    arm=[abs(v) for r in rs for kk,v in r["male_seg_dev_mm"].items() if "arm" in kk] or [0]
    print("%s hidden=%s max_local=%.1f axial=[%.1f,%.1f] tip=%.1f base=%.1f male=%.1f cabeca=%.1f pes=%.1f/%.1f maos=%.1f/%.1f seg=%.2f(perna%.2f coluna%.2f braco%.2f) curl=[%.1f,%.1f] stretch=%.1f off=%.1f tri_dist=%.1f anchor_diff=%s contact_tip=%s distal=%s signed_tip=%s signed_distal=%s signed_shaft=%s n=%s"%(
      os.path.basename(path),d["hidden"],max(r["lateral_mm"] for r in rs),
      min(r["axial_mm"] for r in rs),max(r["axial_mm"] for r in rs),max(r["tip_anchor_mm"] for r in rs),
      max(r["base_rel_male_disp_mm"] for r in rs),max(r["male_disp_mm"] for r in rs),mx("DEF-spine.006"),
      mx("DEF-foot.L"),mx("DEF-foot.R"),mx("DEF-hand.L"),mx("DEF-hand.R"),max(seg),max(leg),max(spi),max(arm),
      min(r["curl_deg"] for r in rs),max(r["curl_deg"] for r in rs),max(r["stretch_mm"] for r in rs),
      rs[0].get("opening_offset_mm",0),rs[0].get("v7_tri_dist_mm",-1),
      [round(r.get("v7_anchor_diff_mm",-1),1) for r in rs],
      [round(r["contact_tip_mm"],1) for r in rs],[round(r["contact_distal_mm"],1) for r in rs],
      [round(r.get("signed_tip_mm",999),1) for r in rs],[round(r.get("signed_distal_mm",999),1) for r in rs],
      [round(r.get("signed_shaft_mm",999),1) for r in rs],rs[0]["contact_n"]),
      "pseudo_tip=%s pseudo_end=%s(%s) pseudo_min=%s(%s) pseudo_shaft=%s axial_orig=%s lat_orig=%s distal_len=%s tris=%s"%(
      [round(r.get("pseudo_tip_mm",999),1) for r in rs],[round(r.get("pseudo_distal_end_mm",999),1) for r in rs],
      [r.get("pseudo_distal_feature","") for r in rs],[round(r.get("pseudo_distal_min_mm",999),1) for r in rs],
      [r.get("pseudo_distal_min_feature","") for r in rs],[round(r.get("pseudo_shaft_mid_mm",999),1) for r in rs],
      [round(r.get("axial_orig_mm",999),1) for r in rs],[round(r.get("lateral_orig_mm",999),1) for r in rs],
      [round(r.get("distal_len_mm",0),1) for r in rs],rs[0].get("pseudo_tris",0)))
