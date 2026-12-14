# ROSE Visual Validation Before Push

## Render and look first

- Render the changed pose or scene in Godot and open the render yourself before you commit, push or announce the result.

- Treat the Godot render as the proof and the Blender render or reference video as the comparison target.

- Validate the body unclothed whenever the front is the body, because clothing can hide defects in silhouette, breasts, belly, legs and pelvis.

- Use clothed renders only as a complement, or as the main proof when the front is the clothing itself.

- Capture the views the change affects and include a profile view and a face close-up whenever the head, torso or silhouette changed.

- Check each pose itself before you report a defect in it, and never transfer a defect found in one pose or one print sheet to another pose without rendering that pose.

- Run only one Godot process at a time in the same project while you render.

## Compare against the reference

- Place your render beside the Blender render or the reference frame and compare shape, silhouette and proportions region by region.

- Send the user a comparison with the V30 frame beside the game character in the same pose, because a game print alone does not let the user judge fidelity.

- Match the pose to the video pose and state plainly when the video framing has no direct equivalent in the game print, so the comparison reads as form judged against form and not as a camera match.

- Name every visible discrepancy you find, however small, and treat any visible difference from the reference as a defect to fix or to record as blocked.

- Do not accept numeric checks alone as visual approval, because bone globals and averages can pass while the result looks wrong.

- Judge creases and local defects with a worst case local measure such as max_local over a small neighbourhood, not with a mean or a p95 value that can hide a small crease.

- Check the profile silhouette as well as the front view, because breast projection and belly contour can fail in profile while the front looks acceptable.

## Decide pass, fix or pivot

- Push and announce only after the render and compare pass shows no visible discrepancy you have not documented.

- State the integration status of every delivery in the same message, as scratch render, integrated in the game poses, or diagnostic only, and never present scratch work as visible in the game or ask for its commit as if committing made it visible in the poses.

- Show the user new prints only when they are visibly better than the last set you showed, and say plainly when a cycle produced diagnosis or preparation without visual gain.

- Send a failing result back for improvement without pushing it, and keep the loop of render, compare, document and optimise running until it passes or the defect is documented as blocked.

- Pivot to a different approach after two or three variants of the same method fail to close the visible gap, instead of repeating small patches on a failing route.

- Raise a foundation or strategy problem to the user as soon as you identify it, even while internal checks pass, and state plainly that gate closure is not visual closure.

- Distinguish a diagnosis, a commit and a verified push in what you report, and never present one as another.

## Record what you learned

- Write what you measured, what worked and what failed in the delivery report, and promote durable lessons to memory.

- Read the previous delivery report before you start the next one so the lesson carries forward instead of repeating the failed route.

- Ask the user for a missing reference instead of inventing behaviour that no reference shows.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

## Alternatives for better results

- Use an independent validator render pass before a push that touches the model, correctives or head affecting poses, because a second look catches defects the author of the change stops noticing.

- Run the full regression only once per batch as a safety net, and put the effort into the specific visual comparison the change needs.

- Bake procedural Eevee shaders to texture or Principled BSDF before you export to GLB, then verify the face and skin in the Godot render rather than trusting the export alone.
