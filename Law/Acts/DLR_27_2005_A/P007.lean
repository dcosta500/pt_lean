import Law.Common
import Law.Coimas.Frames

/-!
# DLR 27/2005/A (Azores): school network, school buildings and their protection zone (batch 007)

## Articles formalized
* 13, 18: five-yearly evaluation of the carta escolar / carta educativa; mandatory revision of the carta
  educativa on non-conformity with the regional network (18 n.º 2) and who may start it.
* 21: activities forbidden in school grounds and in the protection zone (100 m, art. 3 f), read from the DB),
  with the numeric thresholds of al. e), f), l), m), the exception of n.º 2 and the ban of n.º 3.
* 22: construction ban (distance ≥ 1,5 × height clamped to [12 m, 30 m]), the 35º/45º obstruction lines of
  n.º 3, and the existing-building exception of n.º 6; "previsto" per art. 20 n.º 2 (read from the DB).
* 24, 25: authorisation of use (vistoria, 5-year validity, conditioned authorisation limited to the school year)
  and the renewal request deadlines (6 months / 60 days before the term) and the new-vistoria trigger.
* 35: hazardous substances (places, forbidden places, quantity caps 10 l / 150 l, two days' need).
* 37: temporary decorations (support class M3, prior concordance, precautions, removal within 48 h).
* 41: prior concordance requests (required contents by kind, binding opinion, 15-day tacit concordance).
* 48: at least 15 hours a year of civil-protection training per pupil.
* 49: railing within 5 m of the road, entrance visibility 75 m (exceptions 30 km/h, > 20 m), car traffic.
* 55: 60-day notice of desafectação of a private school and end of the servitude.
* 56: coima frames (500–2 500 €, 1 000–5 000 €, 1 000–2 500 €), negligence, 30-day demolition order.
* 58: vistoria of existing buildings (4th school year), one-year correction period, desafectação.
* 59: transitional regime for licensed activities (until licence end, extendable to 10 years) and art. 22 carve-out.

## Modelling choices and readings
* Lengths in centimetres, volumes in litres (5 m³ = 5 000 l), noise in tenths of dB(A), voltage in volts,
  money in cents (`Nat`). Judgment facts ("anomalias que não coloquem em causa a segurança", "afastamento
  adequado", "custo desproporcionado", conformity with the regional network) are `Bool` inputs.
* 22 n.º 2: the prohibited band is "distância … inferior a uma vez e meia a altura …, com o mínimo de 12 m e o
  máximo de 30 m", read as distance < clamp(1,5·h, 12 m, 30 m). Computed in half-centimetres, exactly.
* 22 n.º 3 measures from the school-terrain boundary, n.º 2 from the building or "qualquer ponto do seu
  logradouro"; the comparison theorems assume the same reference point. tan 35º is an input (≈ 0,7002).
* 22 n.º 6 says "o disposto no número anterior" (n.º 5, the optional plan zones) but its object is buildings
  that do not respect the distances; the existing-building exception is modelled for the whole article (note).
* 24 n.º 8 calls the restricted authorisation "condicionada"; 25 n.º 2 calls it "autorização provisória nos
  termos do artigo anterior": read as the same thing (note). 5 years run from emission (same day and month).
* 21 m) says "tensão (maior que) 1 kW": kW is a power unit; read as 1 kV (drafting slip, note).
* 21 f): the 55 dB(A) cap applies only within 7–22 h (7–23 h with "ensino pós-laboral"); outside that window
  al. f) does not apply (n.º 4 still makes the zone a zona sensível under the RGR, not modelled).
* 37 n.º 2 "suportes da classe de reacção ao fogo M3" read as M3 or better (M0–M3).
* 41 n.º 6: a pronouncement after the 15 days does not undo the tacit concordance (reading of "prazo após o qual
  se considera existir concordância tácita"). Days are counted by the caller.
* 59: entry into force is 2005-11-11 (art. 63, "no dia seguinte ao da sua publicação", published 2005-11-10 per
  the DB header). The 10-year limit is the same day and month ten years after the start date of n.º 3/4.
* 56 n.º 5 punishes negligence without a separate maximum, so RGCO art. 17 n.º 4 halves the maximum (imported from
  `Law.Coimas.Frames`); every frame stays non-empty (`negligence_frames_nonempty`).

## Notes (not findings)
* 56 n.º 1 sanctions "n.º 4 do artigo 26.º", and 56 n.º 4 covers "artigos 25.º a 47.º"; arts. 26–30 and 42–47
  are revoked (DB: by DLR 6/2015/A art. 35, in force 2015-03-06). Intentional revocation; the coimas for those
  articles simply lapse. Not modelled beyond `art56_n4_live` listing the live articles.
* 55: the servitude ends only with the owner's notification; failing to notify within 60 days carries no coima
  in art. 56 and the servitude then persists around a closed school (`servitude_persists_without_notice`).
* 56 n.º 2 (5 000 €) exceeds the RGCO default natural-person maximum (3 740,98 €); allowed by RGCO art. 17 n.º 1
  "Se o contrário não resultar de lei" (`art56_n2_above_rgco_default`).

## Findings
none.

## Left out
* 24 n.º 3–5 and 41 n.º 7 (composition of the vistoria team, report contents), 48 n.º 2, 56 n.º 6–9
  (competences, destination of proceeds): organisational parts of formalized articles.
-/

namespace Law.Acts.DLR_27_2005_A.P007

open Law

/-! ## Arts. 13 and 18 — evaluation and revision of the cartas -/

/-- Source: DLR 27/2005/A [corpo] art. 13 n.º 1 (vigor 1900-01-01). The education department must evaluate the
need to revise the carta escolar "de cinco em cinco anos": the next evaluation is due 5 years after the last. -/
def cartaEscolarNextEvaluation (lastYear : Nat) : Nat := lastYear + 5

/-- Source: DLR 27/2005/A [corpo] art. 18 n.º 1 (vigor 1900-01-01). Municipalities evaluate the carta educativa
"de cinco em cinco anos", without prejudice to the revision regime of territorial planning instruments. -/
def cartaEducativaNextEvaluation (lastYear : Nat) : Nat := lastYear + 5

/-- Who may initiate a revision of a carta educativa (art. 18 n.º 2). -/
inductive Initiator | governoRegional | camaraMunicipal | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). Revision is mandatory when the municipal
network is not in conformity with the regional principles/parameters (`nonConform`, judgment input); the process
is started at the request of the Regional Government or the municipality. -/
def cartaEducativaRevisionMandatory (nonConform : Bool) : Bool := nonConform

/-- Source: DLR 27/2005/A [corpo] art. 18 n.º 2 (vigor 1900-01-01). Valid initiator of the revision process. -/
def validRevisionInitiator : Initiator → Bool
  | .governoRegional => true
  | .camaraMunicipal => true
  | .other => false

/-- Source: DLR 27/2005/A [corpo] art. 13 n.º 2 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 18 n.º 3
(vigor 1900-01-01). Revision follows the approval procedure: the revision is valid iff it went through every step
the approval procedure requires (`steps` are the steps done, `approvalSteps` those of the approval procedure). -/
def revisionProcedureOk (approvalSteps steps : List Nat) : Bool := approvalSteps.all (steps.contains ·)

/-! ## Art. 21 — forbidden activities in the protection zone -/

/-- Source: DLR 27/2005/A [corpo] art. 3 f) (vigor 1900-01-01). «Zona de protecção»: "uma zona de 100 m de
largura" measured from the boundary of the school grounds (here in cm; distance 0 = inside the grounds). -/
def protectionZoneWidthCm : Nat := 10000

/-- Source: DLR 27/2005/A [corpo] art. 3 f) (vigor 1900-01-01). A place at `distCm` from the logradouro boundary
is in the protection zone (or in the grounds). -/
def inProtectionZone (distCm : Nat) : Bool := distCm ≤ protectionZoneWidthCm

/-- Description of an activity / installation for art. 21. -/
structure Activity where
  insalubreIncomodaToxicaPerigosa : Bool := false   -- a)
  alcoholBar : Bool := false                         -- b)
  effluentTreatment : Bool := false                  -- c)
  septicTankOrSimilar : Bool := false                -- c) exception
  fuelStation : Bool := false                        -- d)
  lpgOrFuelStorageL : Nat := 0                       -- e) total storage, litres
  noiseLAeqTenthsDb : Nat := 0                       -- f) LAeq of exterior ambient noise, tenths dB(A)
  noiseHour : Nat := 0                               -- f) hour of the measurement (0–23)
  postLaboralTeaching : Bool := false                -- f) "caso funcione o ensino pós-laboral"
  alcoholSaleForbiddenByDL9_2002 : Bool := false     -- g) (classification left to that act)
  gamingRoom : Bool := false                         -- h) DLR 5/2003/A arts. 5.º ff.
  nonProfitArt7n2 : Bool := false                    -- n.º 2 (DLR 5/2003/A art. 7 n.º 2 entities)
  arcadeMachines : Bool := false                     -- i)
  radioInfrastructure : Bool := false                -- j)
  radioErpW : Nat := 0                               -- l) effective radiated power, W
  amateurStation : Bool := false                     -- l) exclusion
  overheadLineVolts : Nat := 0                       -- m) 0 = no overhead line crossing
  cemetery : Bool := false                           -- n)

/-- Source: DLR 27/2005/A [corpo] art. 21 n.º 1 f) (vigor 2010-07-01). The 55 dB(A) window "entre as 7 e as 22
horas, acrescido de mais uma hora, caso funcione o ensino pós-laboral". -/
def inNoiseWindow (hour : Nat) (postLaboral : Bool) : Bool :=
  7 ≤ hour && hour < (if postLaboral then 23 else 22)

/-- Source: DLR 27/2005/A [corpo] art. 21 n.º 1 (vigor 2010-07-01). Activity falls in one of al. a) to n)
(e) > 5 m³; f) LAeq > 55 dB(A) in the window; l) > 50 W except amateur; m) > 1 kV), with the exception of n.º 2
for al. h). -/
def art21Listed (a : Activity) : Bool :=
  a.insalubreIncomodaToxicaPerigosa || a.alcoholBar ||
  (a.effluentTreatment && !a.septicTankOrSimilar) || a.fuelStation ||
  decide (a.lpgOrFuelStorageL > 5000) ||
  (decide (a.noiseLAeqTenthsDb > 550) && inNoiseWindow a.noiseHour a.postLaboralTeaching) ||
  a.alcoholSaleForbiddenByDL9_2002 ||
  (a.gamingRoom && !a.nonProfitArt7n2) ||
  a.arcadeMachines || a.radioInfrastructure ||
  (decide (a.radioErpW > 50) && !a.amateurStation) ||
  decide (a.overheadLineVolts > 1000) || a.cemetery

/-- Source: DLR 27/2005/A [corpo] art. 21 n.º 1 (vigor 2010-07-01); DLR 27/2005/A [corpo] art. 21 n.º 2
(vigor 2010-07-01). Forbidden: a listed activity located in the grounds or in the protection zone. -/
def art21Forbidden (distCm : Nat) (a : Activity) : Bool := inProtectionZone distCm && art21Listed a

/-- Source: DLR 27/2005/A [corpo] art. 21 n.º 3 (vigor 2010-07-01). No licence for variety shows/diversões of
DLR 5/2003/A art. 13 in rooms located in the protection zone. -/
def art21ShowLicensable (distCm : Nat) : Bool := !inProtectionZone distCm

/-- The 55 dB(A) cap does not bind at 22 h without post-laboral teaching, but does with it. -/
theorem noise_window_extension :
    art21Listed { noiseLAeqTenthsDb := 700, noiseHour := 22 } = false ∧
    art21Listed { noiseLAeqTenthsDb := 700, noiseHour := 22, postLaboralTeaching := true } = true := by
  decide

/-! ## Art. 22 — construction ban around schools -/

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Minimum distance, in half-centimetres, for a
construction of height `hCm`: 1,5 × height, "com o mínimo de 12 m e o máximo de 30 m". -/
def minDistanceHalfCm (hCm : Nat) : Nat := max 2400 (min 6000 (3 * hCm))

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Erecting a construction of height `hCm` at
`dCm` from a school building (previsto, em construção ou concluído) or any point of its logradouro is forbidden
iff the distance is below the clamped minimum. -/
def art22n2Forbidden (dCm hCm : Nat) : Bool := decide (2 * dCm < minDistanceHalfCm hCm)

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). An obstacle of height `hCm` at horizontal
distance `xCm` from a boundary point respects the line at angle with tangent `tanMilli`/1000 (35º on the south,
east and west boundaries; 45º, tangent 1, on the north boundary). -/
def belowLine (tanMilli xCm hCm : Nat) : Bool := decide (hCm * 1000 ≤ xCm * tanMilli)

/-- Boundary sides of the school terrain. -/
inductive Side | north | south | east | west
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). Tangent (milli) of the angle per side;
`tan35` is an input (≈ 700). -/
def sideTanMilli (tan35 : Nat) : Side → Nat
  | .north => 1000
  | _ => tan35

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). An existing building that does not respect
the distances may be rebuilt or altered iff it keeps its cércea and volumetry. -/
def existingNonCompliantAlterationAllowed (keepsCercea keepsVolumetry : Bool) : Bool :=
  keepsCercea && keepsVolumetry

/-- Ways a school building counts as "previsto" (art. 20 n.º 2, read from the DB). -/
structure PrevistoFacts where
  adjudicada : Bool
  inCartaEducativa : Bool
  medidasCautelares : Bool
  inPlanoTerritorial : Bool

/-- Source: DLR 27/2005/A [corpo] art. 22 n.º 7 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 20 n.º 2
(vigor 1900-01-01). A school building is "previsto" iff any condition of art. 20 n.º 2 a)–d) holds. -/
def previsto (p : PrevistoFacts) : Bool :=
  p.adjudicada || p.inCartaEducativa || p.medidasCautelares || p.inPlanoTerritorial

/-- Within 12 m every construction is forbidden, whatever its height (even a 0 cm one). -/
theorem within_12m_always_forbidden (d h : Nat) (hd : d < 1200) : art22n2Forbidden d h = true := by
  simp only [art22n2Forbidden, minDistanceHalfCm, decide_eq_true_eq]; omega

/-- From 30 m on, n.º 2 never forbids, whatever the height. -/
theorem beyond_30m_never_forbidden_by_n2 (d h : Nat) (hd : 3000 ≤ d) : art22n2Forbidden d h = false := by
  simp only [art22n2Forbidden, minDistanceHalfCm, decide_eq_false_iff_not]; omega

/-- For constructions up to 20 m, n.º 2 already guarantees the 45º line of n.º 3 (north) and the 35º line on the
other sides for any tangent ≥ 0,667 (tan 35º ≈ 0,7002): n.º 3 adds nothing there. -/
theorem n2_implies_n3_upto_20m (d h t : Nat) (hh : h ≤ 2000) (ht : 667 ≤ t)
    (ok : art22n2Forbidden d h = false) : belowLine t d h = true := by
  simp only [art22n2Forbidden, minDistanceHalfCm, decide_eq_false_iff_not] at ok
  simp only [belowLine, decide_eq_true_eq]
  have h1 : 3 * h ≤ 2 * d := by omega
  have h2 : d * 667 ≤ d * t := Nat.mul_le_mul_left d ht
  omega

/-- "Sem prejuízo do disposto no número anterior": above 30 m height n.º 3 binds where n.º 2 does not — a 40 m
building 30 m from the north boundary passes n.º 2 and fails the 45º line. -/
theorem n3_binds_tall_buildings :
    art22n2Forbidden 3000 4000 = false ∧ belowLine (sideTanMilli 700 .north) 3000 4000 = false := by decide

/-! ## Arts. 24 and 25 — authorisation of use and renewal -/

/-- Source: DLR 27/2005/A [corpo] art. 24 n.º 1 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 24 n.º 2
(vigor 1900-01-01); DLR 27/2005/A [corpo] art. 24 n.º 6 (vigor 1900-01-01). An authorisation may be issued only
after the works are concluded and a vistoria requested by the responsible person was held, and the report
analysed by the director regional. -/
def authorisationIssuable (worksConcluded vistoriaRequested vistoriaHeld reportAnalysed : Bool) : Bool :=
  worksConcluded && vistoriaRequested && vistoriaHeld && reportAnalysed

/-- Outcome of the vistoria (art. 24 n.º 5, n.º 8). -/
inductive Outcome | full | conditioned | rejected
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 24 n.º 8 (vigor 1900-01-01). Conditioned authorisation only when the
anomalies do not endanger users' safety; anomalies that do endanger it lead to rejection. -/
def vistoriaOutcome (anomalies endangerSafety : Bool) : Outcome :=
  if !anomalies then .full else if endangerSafety then .rejected else .conditioned

/-- Source: DLR 27/2005/A [corpo] art. 24 n.º 8 (vigor 1900-01-01). Term of validity: five years from emission;
a conditioned authorisation is restricted to the school year in which it is issued (`schoolYearEnd`). -/
def authorisationTerm (issued schoolYearEnd : Date) : Outcome → Option Date
  | .full => some ⟨issued.y + 5, issued.m, issued.d⟩
  | .conditioned => some schoolYearEnd
  | .rejected => none

/-- Source: DLR 27/2005/A [corpo] art. 24 n.º 1 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 24 n.º 7
(vigor 1900-01-01). A recinto may be used on `day` iff it holds an authorisation (one per recinto) not yet
expired. -/
def useAllowed (issued schoolYearEnd day : Date) (o : Outcome) : Bool :=
  match authorisationTerm issued schoolYearEnd o with
  | some t => decide (issued ≤ day) && decide (day ≤ t)
  | none => false

/-- Six months before a date (day clamped to the target month's length). -/
def subSixMonths (t : Date) : Date :=
  let (y, m) := if t.m > 6 then (t.y, t.m - 6) else (t.y - 1, t.m + 6)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DLR 27/2005/A [corpo] art. 25 n.º 1 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 25 n.º 2
(vigor 1900-01-01). Last day to request the new vistoria and renewal: six months before the term (full
authorisation) or 60 days before it ("autorização provisória", i.e. the conditioned one of art. 24 n.º 8). -/
def renewalRequestDeadline (term : Date) : Outcome → Option Date
  | .full => some (subSixMonths term)
  | .conditioned => some (Date.ofDays (term.toDays - 60))
  | .rejected => none

/-- Source: DLR 27/2005/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). Request is timely iff made by the deadline. -/
def renewalRequestTimely (term request : Date) (o : Outcome) : Bool :=
  match renewalRequestDeadline term o with
  | some dl => decide (request ≤ dl)
  | none => false

/-- Source: DLR 27/2005/A [corpo] art. 25 n.º 3 (vigor 1900-01-01). Structural changes, enlargement or substantial
alteration require a new vistoria and a new authorisation. -/
def newVistoriaRequired (structural enlarged substantiallyAltered : Bool) : Bool :=
  structural || enlarged || substantiallyAltered

/-- Example: authorisation issued 2024-09-15 runs to 2029-09-15; renewal must be requested by 2029-03-15. -/
example : authorisationTerm ⟨2024, 9, 15⟩ ⟨2025, 7, 31⟩ .full = some ⟨2029, 9, 15⟩ ∧
    renewalRequestDeadline ⟨2029, 9, 15⟩ .full = some ⟨2029, 3, 15⟩ := by decide

/-! ## Art. 35 — hazardous substances -/

/-- Kind of place for art. 35. -/
inductive Place | designatedLab | evacuationRoute | riskBorD | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 35 n.º 2 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 35 n.º 3
(vigor 1900-01-01). Use in teaching/experiments only in places designed for it; never production, handling or
storage in evacuation routes or in risk B/D places. -/
def hazardousUseAllowedAt : Place → Bool
  | .designatedLab => true
  | _ => false

/-- Source: DLR 27/2005/A [corpo] art. 35 n.º 4 (vigor 1900-01-01). Quantity in a designated place: at most two
days' need, flammable liquids with flash point < 55 ºC at most 10 l, ≥ 55 ºC at most 150 l. -/
def hazardousQuantityOk (qty twoDaysNeed lowFlashL highFlashL : Nat) : Bool :=
  decide (qty ≤ twoDaysNeed) && decide (lowFlashL ≤ 10) && decide (highFlashL ≤ 150)

/-! ## Art. 37 — temporary decoration -/

/-- Source: DLR 27/2005/A [corpo] art. 37 n.º 2 (vigor 1900-01-01). Temporary decoration with unclassified
materials: support of reaction class M3 or better (`supportClass` = n of Mn, 0–4), prior concordance of the local
civil-protection entity and the three precautions a)–c) (judgment inputs). -/
def temporaryDecorationAllowed (supportClass : Nat) (concordance distanceFromHeat extraMeans
    noNakedFlames : Bool) : Bool :=
  decide (supportClass ≤ 3) && concordance && distanceFromHeat && extraMeans && noNakedFlames

/-- Source: DLR 27/2005/A [corpo] art. 37 n.º 3 (vigor 1900-01-01). Removal within 48 hours after the end of the
activity (`hoursAfterEnd`). -/
def decorationRemovalTimely (hoursAfterEnd : Nat) : Bool := decide (hoursAfterEnd ≤ 48)

/-! ## Art. 41 — prior concordance requests -/

/-- Information items a request may contain (art. 41 n.º 2–5). -/
inductive Info
  | locais | reaccaoFogo | datasTrabalhos | datasDesmontagem          -- n.º 2 (art. 37)
  | natUsosLotacoes | caminhosEvacuacao                              -- n.º 3 (art. 38)
  | natOperacoesMeios | inicioDuracao                                -- n.º 4 (art. 39)
  | meiosCompensatorios | ajustamentosPlano                          -- n.º 5 (all)
  deriving DecidableEq, Repr

/-- Kind of request. -/
inductive ReqKind | art37 | art38 | art39 | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 41 n.º 2 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 41 n.º 3
(vigor 1900-01-01); DLR 27/2005/A [corpo] art. 41 n.º 4 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 41 n.º 5
(vigor 1900-01-01). Items a written request must contain, by kind. -/
def requiredInfo : ReqKind → List Info
  | .art37 => [.locais, .reaccaoFogo, .datasTrabalhos, .datasDesmontagem, .meiosCompensatorios, .ajustamentosPlano]
  | .art38 => [.locais, .natUsosLotacoes, .caminhosEvacuacao, .datasTrabalhos, .meiosCompensatorios,
               .ajustamentosPlano]
  | .art39 => [.locais, .natOperacoesMeios, .inicioDuracao, .meiosCompensatorios, .ajustamentosPlano]
  | .other => [.meiosCompensatorios, .ajustamentosPlano]

/-- Source: DLR 27/2005/A [corpo] art. 41 n.º 1 (vigor 1900-01-01). A request is complete iff written and it
contains every required item. -/
def requestComplete (k : ReqKind) (written : Bool) (given : List Info) : Bool :=
  written && (requiredInfo k).all (given.contains ·)

/-- Source: DLR 27/2005/A [corpo] art. 41 n.º 1 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 41 n.º 6
(vigor 1900-01-01). Binding result: `response = some (day, favourable)` with `day` counted from the request; a
pronouncement within 15 days binds; no pronouncement within 15 days is tacit concordance. -/
def concordanceObtained : Option (Nat × Bool) → Bool
  | some (day, fav) => if day ≤ 15 then fav else true
  | none => true

/-- Under the reading adopted, only a timely unfavourable opinion blocks. -/
theorem only_timely_refusal_blocks (r : Option (Nat × Bool)) :
    concordanceObtained r = false ↔ ∃ day, day ≤ 15 ∧ r = some (day, false) := by
  cases r with
  | none => simp [concordanceObtained]
  | some p =>
    obtain ⟨day, fav⟩ := p
    by_cases h : day ≤ 15 <;> cases fav <;> simp [concordanceObtained, h]

/-! ## Art. 48 — civil-protection training -/

/-- Source: DLR 27/2005/A [corpo] art. 48 n.º 1 (vigor 1900-01-01). Every pupil must receive at least fifteen
hours a year of training on the listed subjects. -/
def trainingHoursOk (hoursThisYear : Nat) : Bool := decide (15 ≤ hoursThisYear)

/-! ## Art. 49 — road insertion and traffic -/

/-- Source: DLR 27/2005/A [corpo] art. 49 n.º 1 (vigor 1900-01-01). Railing mandatory when the exit is less than
5 m (perpendicular) from the edge of the carriageway. -/
def railingRequired (exitDistCm : Nat) : Bool := decide (exitDistCm < 500)

/-- Source: DLR 27/2005/A [corpo] art. 49 n.º 2 (vigor 1900-01-01). An entrance may be placed only where there is
full visibility for at least 75 m in each direction, unless the speed limit is 30 km/h (or less) or the exit is more
than 20 m from the carriageway edge. -/
def entranceAllowed (visLeftCm visRightCm : Nat) (speedLimitKmh : Option Nat) (exitDistCm : Nat) : Bool :=
  (decide (7500 ≤ visLeftCm) && decide (7500 ≤ visRightCm)) ||
  (match speedLimitKmh with | some v => decide (v ≤ 30) | none => false) ||
  decide (exitDistCm > 2000)

/-- Purpose of a vehicle inside the grounds. -/
inductive VehicleUse | emergency | loading | parkingAccess | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 49 n.º 3 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 49 n.º 4
(vigor 1900-01-01). Car traffic inside the grounds is forbidden except emergency, loading/unloading, and access to
marked parking separated by a fence through a private entrance not accessible to pupils. -/
def vehicleAllowed (u : VehicleUse) (marked fenced privateEntrance : Bool) : Bool :=
  match u with
  | .emergency | .loading => true
  | .parkingAccess => marked && fenced && privateEntrance
  | .other => false

/-- An exit more than 20 m away is exempt from both the railing and the visibility condition. -/
theorem far_exit_free (vl vr d : Nat) (s : Option Nat) (hd : d > 2000) :
    railingRequired d = false ∧ entranceAllowed vl vr s d = true := by
  simp only [railingRequired, entranceAllowed, decide_eq_false_iff_not, Bool.or_eq_true, decide_eq_true_eq]
  exact ⟨by omega, Or.inr hd⟩

/-! ## Art. 55 — desafectação of private schools -/

/-- Source: DLR 27/2005/A [corpo] art. 55 n.º 1 (vigor 1900-01-01). The director/owner must notify the mayor
within 60 days of the definitive cessation of educational use (`daysAfterCessation` of the notice). -/
def desafectacaoNoticeTimely (daysAfterCessation : Nat) : Bool := decide (daysAfterCessation ≤ 60)

/-- Source: DLR 27/2005/A [corpo] art. 55 n.º 2 (vigor 1900-01-01). The servitude of arts. 20–22 ends with the
notification (not with the cessation itself). -/
def servitudeInForce (notified : Bool) : Bool := !notified

/-- The servitude persists, however long after cessation, until the notification is made. -/
theorem servitude_persists_without_notice : servitudeInForce false = true := rfl

/-! ## Art. 56 — coimas -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 27/2005/A [corpo] art. 56 n.º 1 (vigor 1900-01-01). Violation of art. 21 n.º 1 or art. 26 n.º 4:
500 € to 2 500 €, without prejudice to coimas of the sectoral legislation. -/
def frameArt21 : Frame := ⟨50000, 250000⟩

/-- Source: DLR 27/2005/A [corpo] art. 56 n.º 2 (vigor 1900-01-01). Violation of art. 22: 1 000 € to 5 000 €. -/
def frameArt22 : Frame := ⟨100000, 500000⟩

/-- Source: DLR 27/2005/A [corpo] art. 56 n.º 4 (vigor 1900-01-01). Safety officer not executing the obligations
of arts. 25 to 47: 1 000 € to 2 500 €. -/
def frameSafety : Frame := ⟨100000, 250000⟩

/-- Live articles in the range "25.º a 47.º" of art. 56 n.º 4 (arts. 26–30 and 42–47 are revoked in the DB). -/
def art56_n4_live : List Nat := [25, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41]

/-- Source: DLR 27/2005/A [corpo] art. 56 n.º 5 (vigor 1900-01-01); DL 433/1982 [corpo] art. 17 n.º 4
(vigor 2002-01-01). Negligence is punishable; since the maximum does not distinguish dolo from negligence, the
negligent coima `c` must lie in [lo, hi/2]. -/
def admissibleCoima (f : Frame) (negligent : Bool) (c : Nat) : Prop :=
  f.lo ≤ c ∧ c ≤ f.hi ∧ (negligent = true → Law.Coimas.n4Allows f.hi c)

/-- Every frame of art. 56 remains non-empty after halving the maximum for negligence. -/
theorem negligence_frames_nonempty :
    ∀ f ∈ [frameArt21, frameArt22, frameSafety], admissibleCoima f true f.lo := by
  intro f hf
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at hf
  rcases hf with rfl | rfl | rfl <;>
    simp [admissibleCoima, Law.Coimas.n4Allows, frameArt21, frameArt22, frameSafety]

/-- The art. 22 maximum exceeds the RGCO default natural-person maximum (allowed: "se o contrário não resultar de
lei"). -/
theorem art56_n2_above_rgco_default : Law.Coimas.rgcoMaxNat < frameArt22.hi := by decide

/-- Source: DLR 27/2005/A [corpo] art. 56 n.º 3 (vigor 1900-01-01). The owner must demolish within 30 days of
notification; otherwise the administration demolishes at the owner's expense. -/
def administrationMayDemolish (daysSinceNotice : Nat) (demolished : Bool) : Bool :=
  !demolished && decide (daysSinceNotice > 30)

/-! ## Art. 58 — existing school buildings -/

/-- Source: DLR 27/2005/A [corpo] art. 58 n.º 1 (vigor 1900-01-01). All buildings in use must be inspected by the
end of the 4th school year after entry into force (`firstSchoolYear` = index of the first school year after entry
into force; school years indexed by starting calendar year). -/
def inspectionDeadlineSchoolYear (firstSchoolYear : Nat) : Nat := firstSchoolYear + 3

/-- Source: DLR 27/2005/A [corpo] art. 58 n.º 2 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 58 n.º 3
(vigor 1900-01-01). A building lacking the conditions has one year of corrective works (`periodEnded`, decided by the
caller); at the end, it is desafectado iff correction is unfeasible or disproportionate. -/
def desafectado (meetsConditions : Bool) (periodEnded : Bool) (unfeasible disproportionate : Bool) : Bool :=
  !meetsConditions && periodEnded && (unfeasible || disproportionate)

/-! ## Art. 59 — transitional regime -/

/-- Source: DLR 27/2005/A [corpo] art. 63 (vigor 1900-01-01). Entry into force "no dia seguinte ao da sua
publicação" (published 2005-11-10). -/
def entryIntoForce : Date := ⟨2005, 11, 11⟩

/-- Source: DLR 27/2005/A [corpo] art. 59 n.º 2 (vigor 1900-01-01). The ten-year limit counted from a start date. -/
def tenYearLimit (start : Date) : Date := ⟨start.y + 10, start.m, start.d⟩

/-- Start of the periods (art. 59 n.º 3–4). -/
inductive StartBasis
  | existingSchool                     -- n.º 1–2: entry into force
  | medidasCautelares (d : Date)       -- n.º 3
  | notification (d : Date)            -- n.º 3
  | cartaApproval (d : Date)           -- n.º 3
  | firstSchoolYearDay (d : Date)      -- n.º 4

/-- Source: DLR 27/2005/A [corpo] art. 59 n.º 3 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 59 n.º 4
(vigor 1900-01-01). Start date of the periods. -/
def startDate : StartBasis → Date
  | .existingSchool => entryIntoForce
  | .medidasCautelares d | .notification d | .cartaApproval d | .firstSchoolYearDay d => d

/-- Source: DLR 27/2005/A [corpo] art. 59 n.º 1 (vigor 1900-01-01); DLR 27/2005/A [corpo] art. 59 n.º 2
(vigor 1900-01-01). A licensed activity of art. 21 n.º 1 may continue on `day` until the end of its licence; if the
licence ends before the ten-year limit it may exceptionally be extended (`extended`) up to that limit. -/
def mayContinue (b : StartBasis) (licenceEnd day : Date) (extended : Bool) : Bool :=
  decide (day ≤ licenceEnd) ||
  (extended && decide (licenceEnd < tenYearLimit (startDate b)) && decide (day ≤ tenYearLimit (startDate b)))

/-- Never beyond the later of the licence end and the ten-year limit. -/
theorem mayContinue_bounded (b : StartBasis) (le day : Date) (e : Bool)
    (h : mayContinue b le day e = true) : day ≤ le ∨ day ≤ tenYearLimit (startDate b) := by
  simp only [mayContinue, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with h | ⟨_, h⟩
  · exact Or.inl h
  · exact Or.inr h

/-- For existing schools the limit is 2015-11-11. -/
example : tenYearLimit (startDate .existingSchool) = ⟨2015, 11, 11⟩ := rfl

/-- Source: DLR 27/2005/A [corpo] art. 59 n.º 5 (vigor 1900-01-01). Art. 22 does not apply to constructions
already licensed at the notification of art. 20 n.º 3 or at the approval of the carta educativa/escolar. -/
def art22Applies (licensedBefore : Bool) : Bool := !licensedBefore

end Law.Acts.DLR_27_2005_A.P007
