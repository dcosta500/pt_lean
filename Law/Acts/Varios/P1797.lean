import Law.Common

/-!
# Varios batch 1797: DL 67/2020 (plant health), DL 8/2007 (IES), DL 87/2024 (electronic citation),
# DL 82/2003 (dangerous preparations), DL 142/2008 (nature conservation)

## Articles formalized
* DL 67/2020 art. 21 (classification of the surviving alíneas as grave / muito grave contraordenações económicas,
  who can commit each, tentativa and negligência punishable), art. 22 (accessory sanctions, 2-year cap on b)-f) from
  the final decision, publicity on grave risk), art. 28 (transitional application of DL 154/2005).
* DL 8/2007 art. 5 (IES deadline: 15th day of the 7th month after the end of the financial year), art. 10 (BDCA
  content, free permanent certificate valid 3 months), art. 20 (free EIRL → unipessoal registration if requested by
  2007-06-30; free certificate of admissibility of the firm).
* DL 87/2024 art. 17 (six-month transitional window for electronic citation of legal persons).
* DL 82/2003 decreto art. 8 (coima frames), art. 9 (distribution 60/20/10/10), art. 11 (production of effects);
  anexo art. 2 (preparation, polymer, dangerous).
* DL 142/2008 art. 14 (classification proposal, public discussion 10-day notice and 20-30 days), art. 23-B (30-day
  deadline, tacit approval, 2-year caducity), art. 29 (Cadastro updated every four years), art. 45 (competence),
  art. 49 (2-year reclassification deadline under loss of status).

## Modelling choices and readings
* "Até <data>" is inclusive. Month arithmetic (`addMonths`) keeps the day and clamps it to the length of the target
  month (3 months from 30 November ends on 28/29 February).
* DL 87/2024 art. 17: entry into force is the third day after publication (art. 18, read from the DB), publication
  2024-11-07 (DB header). "Nos seis meses posteriores" is read as entry ≤ day ≤ entry + 6 months.
* DL 82/2003 art. 11 n.º 1: effects start 180 days after publication (2003-04-23, DB header), counting from the day
  after publication; "a partir dessa data" refers to that date of effects. n.º 2 is read on the same basis (products
  manufactured or imported from 2004-07-30).
* DL 142/2008 art. 23-B: the 30 days are counted in whatever unit the caller supplies (the article itself defers to
  the RJUE); art. 14 n.º 8 duration is the number of days of the discussion period, inclusive.
* DL 8/2007 art. 20 n.º 2 does not repeat the 30 June 2007 limit; both readings are encoded
  (`certFree_readings_differ`).
* DL 67/2020 art. 21: the conduct descriptions turn on facts (pest status, protected zone, notification), which
  are the caller's choice of alínea; the formalization fixes the class and the actor each alínea requires.

## Findings
None.

## Notes (not findings)
* DL 67/2020 art. 21 n.º 1 c) («não tomada imediata de medidas de precaução», grave) and n.º 2 b) («não tomada
  imediata ... de medidas fitossanitárias necessárias para evitar a dispersão da praga», muito grave) both cite
  art. 62 n.º 2 of Reg. 2016/2031 and art. 8 n.º 4; whether "precaution" and "dispersal" measures are distinct is a
  question of fact, not a contradiction. Paired alíneas give the same class to professional and non-professional
  actors (`notify_same_class`, `dispersal_same_class`).
* DL 142/2008 art. 45 n.º 2 cites alíneas f) and g) of art. 43 n.º 1, which are revoked (harmless); n.º 2 names
  only n.º 1 alíneas, so municipal competence does not literally extend to art. 43 n.º 2/3 cases.
* DL 82/2003 art. 9 ends with a stray «»» (DB/amendment artefact). The anexo art. 2 n.º 2 list skips "k" (Portuguese
  lettering).
* DL 82/2003 anexo art. 2 c): as worded in the DB, a polymer needs a simple weight majority of molecules of the same
  molecular weight; encoded literally.
* DL 142/2008 art. 49 and DL 8/2007 art. 20 n.º 1 are spent (deadlines 2010-07-24 and 2007-06-30); formalized as
  stated.

## Left out
DL 87/2024 art. 14 and DL 142/2008 art. 52 (deadlines addressed to the Government, triaged); the contents of the
Reg. (UE) 2016/2031 obligations behind each alínea of DL 67/2020 art. 21; the amounts of the RJCE frames (not in
this batch).
-/

namespace Law.Acts.Varios.P1797
open Law

/-! ## Date helpers -/

/-- Add `k` months to a date, keeping the day and clamping it to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 67/2020 art. 21 — classification of plant-health contraordenações -/

/-- Class of a contraordenação económica under the RJCE. -/
inductive CoClass | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Who may commit an alínea. -/
inductive Actor | profissional | naoProfissional | qualquer | operadorTransporteOuVenda
  deriving DecidableEq, Repr

/-- Surviving alíneas of art. 21 n.º 1 (revoked ones omitted). -/
inductive N1 | b | c | g | h | m | n | o | p | q | r | s | t | u | v | w | x | z | aa | bb | cc | dd | ee | ff
  | gg | hh | jj | kk | ll | mm | nn | oo | qq | tt | xx | yy | zz | ddd
  deriving DecidableEq, Repr

/-- Surviving alíneas of art. 21 n.º 2. -/
inductive N2 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s
  deriving DecidableEq, Repr

/-- An offence of art. 21: an alínea of n.º 1 or of n.º 2. -/
inductive Offence | n1 (al : N1) | n2 (al : N2)
  deriving DecidableEq, Repr

/-- Source: DL 67/2020 [corpo] art. 21 n.º 1 (vigor 2026-08-04). Every live alínea of n.º 1 is grave, of n.º 2 muito grave. -/
def classOf : Offence → CoClass
  | .n1 _ => .grave
  | .n2 _ => .muitoGrave

/-- Source: DL 67/2020 [corpo] art. 21 n.º 1 (vigor 2026-08-04). Actor each alínea requires ("operadores profissionais", "pessoas que não sejam operadores profissionais", others open). -/
def actorN1 : N1 → Actor
  | .b | .c | .m | .n | .p | .z | .bb | .cc | .jj | .kk | .nn | .mm => .profissional
  | .h | .o | .xx | .yy => .naoProfissional
  | .zz => .operadorTransporteOuVenda
  | _ => .qualquer

/-- Source: DL 67/2020 [corpo] art. 21 n.º 2 (vigor 2026-08-04). Actor each alínea of n.º 2 requires. -/
def actorN2 : N2 → Actor
  | .b | .c | .d | .g | .o => .profissional
  | .e | .f | .h | .p => .naoProfissional
  | .j => .profissional   -- operadores profissionais não autorizados
  | _ => .qualquer

def actorOf : Offence → Actor
  | .n1 al => actorN1 al
  | .n2 al => actorN2 al

/-- Whether an agent of kind `a` can commit an offence requiring actor `req`. -/
def actorFits (req a : Actor) : Bool := req == .qualquer || req == a

/-- Source: DL 67/2020 [corpo] art. 21 n.º 3 (vigor 2026-08-04). Liability: actor fits; tentativa and negligência are punishable (n.º 3), so neither excludes it. -/
def liable (o : Offence) (agent : Actor) (_attemptOnly _negligent : Bool) : Bool :=
  actorFits (actorOf o) agent

/-- Failure to notify suspicion/presence of a Union quarantine pest: same class for both actor kinds (n.º 1 c / h). -/
theorem notify_same_class : classOf (.n1 .c) = classOf (.n1 .h) ∧
    actorN1 .c = .profissional ∧ actorN1 .h = .naoProfissional := ⟨rfl, rfl, rfl⟩

/-- Failure to take measures against dispersal: muito grave for both actor kinds (n.º 2 b / e). -/
theorem dispersal_same_class : classOf (.n2 .b) = classOf (.n2 .e) ∧ classOf (.n2 .b) = .muitoGrave := ⟨rfl, rfl⟩

/-- Passport issued by an authorised operator in breach of art. 84 n.º 1 is grave (n.º 1 jj), by an unauthorised one
muito grave (n.º 2 j): authorisation is what raises the class. -/
theorem passport_authorisation_cliff : classOf (.n1 .jj) = .grave ∧ classOf (.n2 .j) = .muitoGrave := ⟨rfl, rfl⟩

/-- Tentativa and negligência never change liability. -/
theorem attempt_negligence_irrelevant (o : Offence) (a : Actor) (t n : Bool) :
    liable o a t n = liable o a false false := rfl

/-! ## DL 67/2020 art. 22 — accessory sanctions -/

inductive Accessory | perdaObjetos | interdicaoProfissao | privacaoSubsidio | privacaoFeiras
  | encerramento | suspensaoAutorizacoes
  deriving DecidableEq, Repr

/-- Source: DL 67/2020 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Sanctions b) to f) last at most two years from the final decision; a) has no duration. -/
def accessoryEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  match s with
  | .perdaObjetos => none
  | _ => some (addMonths finalDecision 24)

/-- Source: DL 67/2020 [corpo] art. 22 n.º 1 (vigor 1900-01-01). An accessory sanction is applied only together with a coima, and (b-f) must end by the cap. -/
def accessoryValid (s : Accessory) (withCoima : Bool) (finalDecision endDate : Date) : Bool :=
  withCoima &&
  match accessoryEnd s finalDecision with
  | none => true
  | some cap => decide (endDate ≤ cap)

/-- Source: DL 67/2020 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Publicity of the final decision by editais is mandatory when the conduct caused a grave risk of spreading harmful organisms. -/
def publicityRequired (graveRisk : Bool) : Bool := graveRisk

theorem accessory_cap_example : accessoryEnd .encerramento ⟨2026, 3, 1⟩ = some ⟨2028, 3, 1⟩ := by decide

/-! ## DL 67/2020 art. 28 — transitional application of DL 154/2005 -/

inductive TransMatter | art53_1a | art54_1_3 | taxas | portarias
  deriving DecidableEq, Repr

/-- Source: DL 67/2020 [corpo] art. 28 (vigor 1900-01-01). Whether DL 154/2005 (or its fees / portarias) still applies on `day`: n.º 1 a) until 2020-12-13, b) until 2022-12-13; n.º 2 until the fee portaria; n.º 3 until revoking acts. -/
def dl154Applies (mat : TransMatter) (day : Date) (feePortariaPublished revokingActPublished : Bool) : Bool :=
  match mat with
  | .art53_1a => decide (day ≤ ⟨2020, 12, 13⟩)
  | .art54_1_3 => decide (day ≤ ⟨2022, 12, 13⟩)
  | .taxas => !feePortariaPublished
  | .portarias => !revokingActPublished

/-- At the DB snapshot, the n.º 1 transitional regimes have both expired. -/
theorem n1_spent (f r : Bool) : dl154Applies .art53_1a snapshot f r = false ∧
    dl154Applies .art54_1_3 snapshot f r = false := by decide +revert

/-! ## DL 8/2007 art. 5 — IES deadline -/

/-- Source: DL 8/2007 [corpo] art. 5 n.º 1 (vigor 2018-11-01). Last day for the IES: day 15 of the 7th month after the month the financial year ends, business day or not. -/
def iesDeadline (yearEnd : Date) : Date :=
  let idx := yearEnd.y * 12 + (yearEnd.m - 1) + 7
  ⟨idx / 12, idx % 12 + 1, 15⟩

/-- Source: DL 8/2007 [corpo] art. 5 n.º 2 (vigor 2018-11-01). The IES is on time iff its electronic submission date is not after the deadline. -/
def iesOnTime (yearEnd submission : Date) : Bool := decide (submission ≤ iesDeadline yearEnd)

example : iesDeadline ⟨2025, 12, 31⟩ = ⟨2026, 7, 15⟩ := by decide
example : iesDeadline ⟨2025, 6, 30⟩ = ⟨2026, 1, 15⟩ := by decide

/-- The deadline never moves for weekends: for 2022 it fell on Saturday 2023-07-15 and stands. -/
theorem ies_saturday_deadline : iesDeadline ⟨2022, 12, 31⟩ = ⟨2023, 7, 15⟩ ∧
    Date.weekday ⟨2023, 7, 15⟩ = 5 := by decide

/-! ## DL 8/2007 art. 10 — BDCA -/

inductive BdcaItem | contasIES | safTContabilidade | outraNaoPrestacaoContas
  deriving DecidableEq, Repr

/-- Source: DL 8/2007 [corpo] art. 10 n.º 1 (vigor 2018-11-01). Only the IES information on the duty of art. 2 n.º 1 c) belongs in the BDCA; never the SAF-T (PT) accounting file (n.º 4). -/
def bdcaMayContain : BdcaItem → Bool
  | .contasIES => true
  | _ => false

/-- Source: DL 8/2007 [corpo] art. 10 n.º 5 (vigor 2018-11-01). Each registration of accounts gives a free permanent certificate valid for three months. -/
def certidaoValida (issued day : Date) : Bool := decide (issued ≤ day ∧ day ≤ addMonths issued 3)

/-- Source: DL 8/2007 [corpo] art. 10 n.º 5 (vigor 2018-11-01). Cost of that certificate. -/
def certidaoCusto : Cents := 0

example : certidaoValida ⟨2026, 11, 30⟩ ⟨2027, 2, 28⟩ = true ∧ certidaoValida ⟨2026, 11, 30⟩ ⟨2027, 3, 1⟩ = false := by
  decide

/-! ## DL 8/2007 art. 20 — EIRL → sociedade unipessoal -/

/-- Source: DL 8/2007 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Registration of the transformation is free if requested by 2007-06-30, whatever the date of the title. -/
def registoGratuito (requested _titled : Date) : Bool := decide (requested ≤ ⟨2007, 6, 30⟩)

/-- Source: DL 8/2007 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Certificate of admissibility of the firm needed for the transformation: free. `deadlineApplies` chooses whether n.º 1's date limit carries over. -/
def certAdmissibilidadeGratuito (deadlineApplies : Bool) (requested : Date) : Bool :=
  !deadlineApplies || decide (requested ≤ ⟨2007, 6, 30⟩)

theorem certFree_readings_differ :
    certAdmissibilidadeGratuito false ⟨2026, 1, 1⟩ ≠ certAdmissibilidadeGratuito true ⟨2026, 1, 1⟩ := by decide

theorem registo_title_irrelevant (r t₁ t₂ : Date) : registoGratuito r t₁ = registoGratuito r t₂ := rfl

/-! ## DL 87/2024 art. 17 — transitional period -/

/-- Source: DL 87/2024 [corpo] art. 18 (vigor 1900-01-01). Entry into force: third day after publication (2024-11-07). -/
def dl87Entry : Date := Date.addDays ⟨2024, 11, 7⟩ 3

/-- Source: DL 87/2024 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The six months after entry into force. -/
def inTransition (day : Date) : Bool := decide (dl87Entry ≤ day ∧ day ≤ addMonths dl87Entry 6)

/-- Outcome of the transitional rule for an electronic citation of a legal person. -/
structure CitationRegime where
  applyN13 : Bool        -- art. 246 n.º 13 CPC applies
  applyN9 : Bool         -- art. 246 n.º 9 CPC applies
  feeRCP9_2 : Bool       -- fee of art. 9 n.º 2 RCP is due
  deriving DecidableEq, Repr

/-- Source: DL 87/2024 [corpo] art. 17 (vigor 1900-01-01). In the window, if e-citation fails for lack of a registered address, n.º 13 applies (n.º 1); n.º 9 and the RCP fee do not apply in the window (n.º 2). Outside the window the rule is silent (the new CPC applies). -/
def transitionalRegime (day : Date) (failedForNoAddress : Bool) : Option CitationRegime :=
  if inTransition day then
    some ⟨failedForNoAddress, false, false⟩
  else none

theorem dl87_window : dl87Entry = ⟨2024, 11, 10⟩ ∧ inTransition ⟨2025, 5, 10⟩ = true ∧
    inTransition ⟨2025, 5, 11⟩ = false := by decide

/-! ## DL 82/2003 art. 8 — coimas -/

/-- Source: DL 82/2003 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Frame (min, max) in cents for placing dangerous preparations on the market in breach of art. 2. -/
def frameArt2 (colectiva : Bool) : Cents × Cents :=
  if colectiva then (250000, 4489000) else (125000, 374000)

/-- Source: DL 82/2003 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Frame (min, max) in cents for breach of art. 4. -/
def frameArt4 (colectiva : Bool) : Cents × Cents :=
  if colectiva then (125000, 2500000) else (50000, 250000)

/-- Source: DL 82/2003 [decreto] art. 8 n.º 3 (vigor 1900-01-01). A coima is within the frame; negligence and attempt are punishable (n.º 3). -/
def coimaValid (frame : Cents × Cents) (c : Cents) : Bool := decide (frame.1 ≤ c ∧ c ≤ frame.2)

/-- Source: DL 82/2003 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Accessory sanctions available "em função da gravidade". -/
inductive Acess8 | privacaoSubsidios | suspensaoLicencas
  deriving DecidableEq, Repr

/-- The art. 4 frames sit inside the art. 2 frames for the same kind of offender except at the bottom for a
natural person (500 € < 1 250 €), and a legal person's art. 4 minimum equals a natural person's art. 2 minimum. -/
theorem frames_compare :
    (frameArt4 false).2 < (frameArt2 false).2 ∧ (frameArt4 true).2 < (frameArt2 true).2 ∧
    (frameArt4 true).1 = (frameArt2 false).1 ∧ (frameArt4 false).1 < (frameArt2 false).1 := by decide

/-- Every frame is non-empty and the legal-person frame dominates the natural-person one. -/
theorem frames_ordered (b : Bool) :
    (frameArt2 b).1 ≤ (frameArt2 b).2 ∧ (frameArt4 b).1 ≤ (frameArt4 b).2 ∧
    (frameArt2 false).2 ≤ (frameArt2 true).2 ∧ (frameArt4 false).2 ≤ (frameArt4 true).2 := by
  cases b <;> decide

/-! ## DL 82/2003 art. 9 — destination of coimas -/

/-- Source: DL 82/2003 [decreto] art. 9 n.º 2 (vigor 2013-11-06). Shares in milli-percent: State, instructing entity, deciding entity (ASAE, n.º 1), DGAE. -/
def shares : List Rate := [60000, 20000, 10000, 10000]

theorem shares_total : shares.foldl (· + ·) 0 = 100000 := by decide

/-! ## DL 82/2003 art. 11 — production of effects -/

/-- Source: DL 82/2003 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Effects 180 days after publication (2003-04-23). -/
def effectsDate : Date := Date.addDays ⟨2003, 4, 23⟩ 180

/-- Source: DL 82/2003 [decreto] art. 11 (vigor 1900-01-01). Whether the decree applies to a preparation manufactured or imported on `made`: from the effects date, or from 2004-07-30 for plant-protection products and biocides (n.º 2). -/
def appliesTo (phytoOrBiocide : Bool) (made : Date) : Bool :=
  if phytoOrBiocide then decide (⟨2004, 7, 30⟩ ≤ made) else decide (effectsDate ≤ made)

theorem effects_date : effectsDate = ⟨2003, 10, 20⟩ := by decide

/-- A biocide made between the general date and 2004-07-30 is outside the decree while an ordinary preparation is in. -/
theorem biocide_gap : appliesTo false ⟨2004, 1, 1⟩ = true ∧ appliesTo true ⟨2004, 1, 1⟩ = false := by decide

/-! ## DL 82/2003 anexo art. 2 — definitions -/

/-- Source: DL 82/2003 [anexo] art. 2 n.º 1 b) (vigor 1900-01-01). A preparation is a mixture or solution of two or more substances. -/
def isPreparation (nSubstances : Nat) : Bool := 2 ≤ nSubstances

/-- Weight data of a candidate polymer (any common unit). -/
structure PolymerData where
  total : Nat             -- total weight
  w3Units : Nat           -- weight of molecules with ≥ 3 monomer units bonded to another unit or reactant
  wSameMW : Nat           -- weight of the largest group of molecules of the same molecular weight
  rangeByUnits : Bool     -- MW differences arise mainly from the number of monomer units

/-- Source: DL 82/2003 [anexo] art. 2 n.º 1 c) (vigor 1900-01-01). Polymer as worded: simple weight majority of ≥3-unit molecules, simple weight majority of same-MW molecules, and a range governed by unit count. -/
def isPolymer (p : PolymerData) : Bool :=
  decide (p.total < 2 * p.w3Units) && decide (p.total < 2 * p.wSameMW) && p.rangeByUnits

/-- Danger categories of n.º 2 a)-p). -/
inductive Danger | explosiva | comburente | extremamenteInflamavel | facilmenteInflamavel | inflamavel
  | muitoToxica | toxica | nociva | corrosiva | irritante | sensibilizante | cancerigena | mutagenica
  | toxicaReproducao | perigosaAmbiente
  deriving DecidableEq, Repr

/-- Source: DL 82/2003 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Dangerous iff classified in at least one category. -/
def isDangerous (cats : List Danger) : Bool := !cats.isEmpty

/-! ## DL 142/2008 art. 14 — classification of protected areas -/

structure Proposal where
  caracterizacao : Bool
  justificacaoComAvaliacaoCientifica : Bool
  tipologia : Bool

/-- Source: DL 142/2008 [corpo] art. 14 n.º 1 (vigor 2015-10-20). A proposal must carry elements a), b) (including the scientific assessment) and c). -/
def proposalComplete (p : Proposal) : Bool :=
  p.caracterizacao && p.justificacaoComAvaliacaoCientifica && p.tipologia

/-- Source: DL 142/2008 [corpo] art. 14 n.º 8 (vigor 2015-10-20). Public discussion announced ≥ 10 days ahead, lasting 20 to 30 days. -/
def discussionValid (announced start : Date) (durationDays : Nat) : Bool :=
  decide (announced.toDays + 10 ≤ start.toDays) && decide (20 ≤ durationDays ∧ durationDays ≤ 30)

/-- Source: DL 142/2008 [corpo] art. 14 n.º 6 (vigor 2015-10-20). Classification requires a valid prior public discussion, hearing of the municipalities, and (n.º 2) technical agreement of the national authority. -/
def mayClassify (p : Proposal) (announced start : Date) (durationDays : Nat) (municipiosOuvidos concordancia : Bool) : Bool :=
  proposalComplete p && discussionValid announced start durationDays && municipiosOuvidos && concordancia

/-- Source: DL 142/2008 [corpo] art. 14 n.º 4 (vigor 2015-10-20). The RCM may suspend municipal/intermunicipal plans only when a programa especial is mandatory. -/
def maySuspendPlans (programaEspecialObrigatorio : Bool) : Bool := programaEspecialObrigatorio

/-! ## DL 142/2008 art. 23-B — conditioned activities -/

inductive OpinionState | pendente | tacitoFavoravel | dispensado
  deriving DecidableEq, Repr

/-- Source: DL 142/2008 [corpo] art. 23-B n.º 3 (vigor 2023-02-11). Without an express answer, after 30 days the opinion/authorisation counts as favourable (n.º 4); a favourable AIA/AIncA pronouncement dispenses it (n.º 5). -/
def opinionState (elapsedDays : Nat) (answered aiaFavoravel : Bool) : Option OpinionState :=
  if aiaFavoravel then some .dispensado
  else if answered then none
  else if 30 < elapsedDays then some .tacitoFavoravel else some .pendente

/-- Source: DL 142/2008 [corpo] art. 23-B n.º 6 (vigor 2023-02-11). Opinions/authorisations lapse after two years, unless integrated in urban-control or activity-licensing procedures, whose own period prevails. -/
def opinionExpiry (issued : Date) (integrated : Option Date) : Date :=
  match integrated with
  | some d => d
  | none => addMonths issued 24

/-- Source: DL 142/2008 [corpo] art. 23-B n.º 9 (vigor 2023-02-11). An n.º 8 exceptional authorisation requires no significant negative impacts on natural resources. -/
def exceptionalAuthOk (expressConditionsInProgram significantNegativeImpact : Bool) : Bool :=
  expressConditionsInProgram && !significantNegativeImpact

theorem silence_is_favourable (n : Nat) (h : 30 < n) : opinionState n false false = some .tacitoFavoravel := by
  simp [opinionState, h]

/-! ## DL 142/2008 art. 29 — Cadastro -/

/-- Source: DL 142/2008 [corpo] art. 29 n.º 4 (vigor 1900-01-01). The Cadastro must be updated at least every four years, and whenever conservation requires it; each update proposal goes to public consultation. -/
def cadastroUpdateDue (lastUpdateYear year : Nat) (justified : Bool) : Bool :=
  justified || decide (lastUpdateYear + 4 ≤ year)

/-! ## DL 142/2008 art. 45 — competence -/

inductive Authority | autoridadeNacionalOuIGAOT | municipio | capitaoPorto | igamaot
  deriving DecidableEq, Repr

/-- Source: DL 142/2008 [corpo] art. 45 (vigor 2015-10-20). Authorities competent to process an infraction of art. 43 n.º 1 alínea `al` (letter as char; `none` for other offences): maritime areas → capitão do porto (n.º 4); else national authority/IGAOT (n.º 1), municipalities too for a)-d), f)-i) (n.º 2); IGAMAOT when the inspecting entity lacks competence (n.º 5). -/
def competent (al : Option Char) (maritime inspectorCompetent : Bool) : List Authority :=
  if maritime then [.capitaoPorto]
  else if !inspectorCompetent then [.igamaot]
  else
    let mun := match al with
      | some c => ['a', 'b', 'c', 'd', 'f', 'g', 'h', 'i'].contains c
      | none => false
    if mun then [.autoridadeNacionalOuIGAOT, .municipio] else [.autoridadeNacionalOuIGAOT]

/-- Source: DL 142/2008 [corpo] art. 45 n.º 3 (vigor 2015-10-20). A municipality starting proceedings must notify the national authority immediately. -/
def mustNotifyNational (who : Authority) : Bool := who == .municipio

/-- Alínea e) (lagoon/marine configuration) is not municipal; h) is. -/
theorem municipal_split : Authority.municipio ∉ competent (some 'e') false true ∧
    Authority.municipio ∈ competent (some 'h') false true := by decide

/-! ## DL 142/2008 art. 49 — existing protected areas -/

/-- Source: DL 142/2008 [corpo] art. 49 n.º 2 (vigor 1900-01-01). Deadline: two years from publication (2008-07-24). -/
def reclassDeadline : Date := addMonths ⟨2008, 7, 24⟩ 24

/-- Source: DL 142/2008 [corpo] art. 49 n.º 3 (vigor 1900-01-01). A listed sítio classificado loses its DL 613/76 status iff reclassification was justified and not done by the deadline. -/
def losesStatusN2 (justified : Bool) (reclassified : Option Date) : Bool :=
  justified && match reclassified with
    | some d => !decide (d ≤ reclassDeadline)
    | none => true

/-- Source: DL 142/2008 [corpo] art. 49 n.º 4 (vigor 1900-01-01). The n.º 4 areas lose their protection status unless the weighing was made within the two years. -/
def losesStatusN4 (weighed : Option Date) : Bool :=
  match weighed with
  | some d => !decide (d ≤ reclassDeadline)
  | none => true

/-- Under n.º 2 a sítio whose reclassification was not justified keeps its status without any act; under n.º 4 the
mere absence of the weighing is fatal. -/
theorem n2_vs_n4 : losesStatusN2 false none = false ∧ losesStatusN4 none = true ∧
    reclassDeadline = ⟨2010, 7, 24⟩ := by decide

end Law.Acts.Varios.P1797
