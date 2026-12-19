import Law.Common

/-!
# Varios batch 1889 — DL 167/2004, DL 159/2006, DL 43/2006, DL 40/2006, DL 34/2009, DL 10/2009,
# DL 196/2012 (and DL 18/2014, triaged)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 167/2004 [decreto]` (nutrition labelling of foodstuffs):
  art. 14 coima frames (750–3 740 € natural persons, up to 44 890 € legal persons, halved for attempt
  and negligence); art. 15 accessory sanctions (b) to g) at most two years from the res judicata);
  art. 17 split of the coima proceeds (60/10/20/10 %).
* `DL 159/2006 [decreto]` (vacant buildings, "devolutos"): art. 2 (one year of vacancy, indícios,
  low-consumption thresholds 7 m³ / 35 kWh); art. 2-A (urban-pressure zone: basis of delimitation,
  five-year duration); art. 3 (exceptions a)–h)); art. 5 n.ºs 2–3 (utilities' list by 1 October,
  with the matrix identification).
* `DL 43/2006 [corpo]` (postage reimbursement for publications): art. 5 (authorisation: file,
  10-day decision period, retroactive effect, mandatory requisite); art. 19 (accessory privation ≤ 2
  years).
* `DL 40/2006 [decreto]` (ramp inspections of aircraft): art. 2 n.º 2 (exclusions: State aircraft;
  aircraft under 5 700 kg MTOW not in commercial air transport).
* `DL 34/2009 [decreto]` (exceptional public-procurement regime): art. 3 (minimum periods in the
  restricted procedure: 15 / 10 days for applications, 10 days for tenders); art. 5 (ajuste directo
  ceilings: Directive 2004/18/CE thresholds as parameters, 2 000 000 € for energy efficiency);
  art. 7 (prior hearing reduced to three working days); art. 11 (temporal scope: decision to contract
  by 2010-12-31, ajuste directo by 2009-12-31).
* `DL 10/2009 [corpo]` (mandatory sports insurance): art. 21 (500–3 000 € per uninsured agent,
  negligence halved); art. 23 n.º 3 (split 60/10/30 %).
* `DL 196/2012 [corpo]` (II, I. P.): art. 13 (pay of intermediate managers as a percentage of the
  vogal's total pay: ≤ 75 %, ≤ 65 %, = 50 %); art. 14 (eligibility: licenciatura, aptitude, 6 / 4
  years of experience).

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Law.Common`).
* DL 167/2004 art. 14 n.º 1 states a minimum (750 €) only before "para as pessoas singulares"; for
  legal persons it gives only "até ao montante máximo de (euro) 44 890". Reading `sharedMin` takes the
  750 € minimum for both; reading `rgcoMin` leaves the legal-person minimum as a parameter (n.º 3
  makes the RGCO subsidiary; its value is not read here). n.º 2 halves both limits (integer cents;
  all limits are even, so the halving is exact).
* "Durante um ano" / "há menos de um ano" / "período de um ano a contar da data da aquisição" are
  encoded as the same calendar date one year later (`plusOneYear`); 29 February starts are left
  as given (the DB text does not say how to count them).
* DL 159/2006 art. 2 n.º 2 c) "consumos cuja faturação relativa não exceda, em cada ano, consumos
  superiores a 7 m3 … e de 35 kWh" is read as billed annual consumption ≤ 7 m³ *and* ≤ 35 kWh
  ("cumulativa"). Desocupação itself (n.º 1) is a finding of fact: the indícios of n.º 2 are
  evidence, not a definition, and n.º 3 says higher consumptions do not exclude classification. So
  `devoluto` takes the established one-year vacancy as an input, and `indicio` is a separate test.
* Art. 2-A n.º 5's five years are counted from the publication of the aviso (n.º 3) — modelling
  choice; the text does not say from when. Judgments of n.ºs 1–2 are `Bool` inputs.
* DL 43/2006 art. 5 n.º 2 "dez dias": the counting rule (calendar or working days) is not in the
  article; `authTimely` takes the elapsed count under whatever rule applies.
* DL 34/2009 art. 5: the Directive 2004/18/CE art. 7 b)/c) thresholds are not in the DB text and are
  parameters. For concessions of works (n.º 3) the base admissibility under art. 1 n.º 2 (not in
  this batch) is a `Bool` input.
* DL 196/2012 art. 13 n.º 4: the despacho value is a parameter; n.º 5 makes the n.º 3 caps cover all
  pay components, so the despacho value must also respect them.

## Theorems
* `dl167_frame_nonempty`: every DL 167/2004 frame (both readings, halved or not) has min ≤ max.
* `dl167_proceeds_total`, `dl10_proceeds_total`: the splits add up to 100 %.
* `dl159_high_consumption_still_indicio`: n.º 3 is consistent with n.º 2 d) — consumption above
  the c) thresholds still leaves the vistoria route.
* `dl159_low_inclusive`: the 7 m³ / 35 kWh thresholds are inclusive.
* `dl159_exception_blocks`: no excepted building is devoluto, whatever the vacancy.
* `dl40_boundary_5700`: an aircraft of exactly 5 700 kg is in scope even if not commercial.
* `dl34_energy_cap`: under art. 5 n.º 3 ajuste directo for energy-efficiency works never reaches
  2 000 000 €, whatever the Directive threshold; `dl34_ajuste_window_strict`: the ajuste-directo window
  of art. 11 n.º 2 is strictly inside the general window of n.º 1 (2010 decisions get the regime but
  not ajuste directo).
* `dl10_negligence_half`: the negligence frame for n agents is exactly half the doloso frame.
* `dl196_caps_ordered`: secretary (50 %) < unit director cap (65 %) < department director cap (75 %);
  `dl196_grade1_imp_grade2`: whoever is eligible for a 1st-grade post is eligible for a 2nd-grade one.

## Notes (not findings)
* DL 34/2009 art. 5 is shown with vigor 2010-06-12 while art. 11 n.º 2 limits the ajuste directo of
  this decree-law to decisions to contract up to 2009-12-31; the amending act was not read, so no
  claim is made about why art. 5 was amended after the window closed. The whole regime is spent
  (decisions to contract after 2010-12-31 are outside it); the articles are formalized because
  art. 11 itself states the temporal rule.
* DL 159/2006 art. 2 n.º 2 c): the double negative "não exceda … consumos superiores a" is a drafting
  slip with only one sensible reading (see above).
* DL 10/2009 art. 21 classifies the offence as "muito grave" but fixes its own amounts; the general
  sports-offence classes are not read here.

## Findings
None.

## Left out (triaged)
DL 167/2004 art. 16, DL 43/2006 art. 20, DL 40/2006 art. 11 (competence), DL 18/2014 arts. 8–10
(missions and attributions of GPP, DGAV, DGADR).
-/

namespace Law.Acts.Varios.P1889

open Law

/-- Same calendar date one year later (modelling of "um ano"). -/
def plusOneYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-! ## DL 167/2004 — nutrition labelling -/

inductive Agent | singular | colectiva
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- How the legal-person minimum of art. 14 n.º 1 is read. -/
inductive MinReading
  /-- the 750 € minimum applies to both kinds of agent -/
  | sharedMin
  /-- the legal-person minimum comes from elsewhere (RGCO, subsidiary under n.º 3) -/
  | rgcoMin (m : Cents)

/-- Source: DL 167/2004 [decreto] art. 14 n.º 1 (vigor 2010-05-29). Coima frame: 750–3 740 € for natural persons, up to 44 890 € for legal persons; n.º 2 halves both limits for attempt or negligence. -/
def dl167Frame (r : MinReading) (a : Agent) (attemptOrNegligence : Bool) : Frame :=
  let base : Frame :=
    match a with
    | .singular => ⟨75000, 374000⟩
    | .colectiva =>
      match r with
      | .sharedMin => ⟨75000, 4489000⟩
      | .rgcoMin m => ⟨m, 4489000⟩
  if attemptOrNegligence then ⟨base.min / 2, base.max / 2⟩ else base

/-- Source: DL 167/2004 [decreto] art. 14 n.º 1 a) b) (vigor 2010-05-29). The two offences: marketing in breach of art. 4 n.º 2 / art. 5, or with nutrition labelling not complying with arts. 6–12. -/
def dl167Offence (breachArt4n2OrArt5 breachArts6to12 : Bool) : Bool :=
  breachArt4n2OrArt5 || breachArts6to12

def Frame.contains (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x) && decide (x ≤ f.max)

theorem dl167_frame_nonempty (a : Agent) (h : Bool) :
    (dl167Frame .sharedMin a h).min ≤ (dl167Frame .sharedMin a h).max := by
  cases a <;> cases h <;> decide

/-- Accessory sanctions of art. 15 n.º 1 a)–g). -/
inductive Acessoria
  | perdaObjectos | interdicaoProfissao | privacaoSubsidio | privacaoFeiras
  | privacaoConcursos | encerramento | suspensaoLicencas
  deriving DecidableEq, Repr

/-- Source: DL 167/2004 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Maximum duration in months: b) to g) last at most two years from the res judicata; a) (loss of objects) has no duration. -/
def dl167AccMaxMonths : Acessoria → Option Nat
  | .perdaObjectos => none
  | _ => some 24

/-- Source: DL 167/2004 [decreto] art. 15 n.º 1 (vigor 1900-01-01). An accessory sanction may be imposed only together with the coima and when the RGCO requisites (a judgment input) are met; timed sanctions must respect the two-year cap. -/
def dl167AccLawful (s : Acessoria) (withCoima rgcoRequisites : Bool) (months : Nat) : Bool :=
  withCoima && rgcoRequisites &&
    match dl167AccMaxMonths s with
    | none => true
    | some m => decide (months ≤ m)

/-- Recipients of the coima proceeds. -/
inductive Recipient167 | estado | autuante | instrutora | cacmep
  deriving DecidableEq, Repr

/-- Source: DL 167/2004 [decreto] art. 17 (vigor 2010-05-29). Share of the coima proceeds (milli-percent): 60 % State, 10 % entity that drew up the auto, 20 % instructing entity, 10 % CACMEP. -/
def dl167Share : Recipient167 → Rate
  | .estado => 60000
  | .autuante => 10000
  | .instrutora => 20000
  | .cacmep => 10000

theorem dl167_proceeds_total :
    dl167Share .estado + dl167Share .autuante + dl167Share .instrutora + dl167Share .cacmep
      = 100000 := by decide

/-! ## DL 159/2006 — vacant buildings -/

/-- Annual billed consumption and other evidence about a building. -/
structure Evidence where
  noContracts : Bool          -- a) no telecom/water/gas/electricity contracts in force
  noBilling : Bool            -- b) no billing of water, gas, electricity, telecom
  waterM3 : Nat               -- c) billed water in the year
  elecKWh : Nat               -- c) billed electricity in the year
  vistoriaAttests : Bool      -- d) vistoria under DL 555/99 art. 90 attests vacancy

/-- Source: DL 159/2006 [decreto] art. 2 n.º 2 c) (vigor 2019-05-22). Low consumption: billed water ≤ 7 m³ and electricity ≤ 35 kWh in the year, cumulatively. -/
def lowConsumption (e : Evidence) : Bool := decide (e.waterM3 ≤ 7) && decide (e.elecKWh ≤ 35)

/-- Source: DL 159/2006 [decreto] art. 2 n.º 2 (vigor 2019-05-22). There is an indício of vacancy if any of a)–d) holds; n.º 3: higher consumption does not exclude classification through d). -/
def indicio (e : Evidence) : Bool :=
  e.noContracts || e.noBilling || lowConsumption e || e.vistoriaAttests

theorem dl159_low_inclusive (e : Evidence) (hw : e.waterM3 = 7) (he : e.elecKWh = 35) :
    lowConsumption e = true := by
  simp [lowConsumption, hw, he]

theorem dl159_high_consumption_still_indicio (e : Evidence) (_hw : 7 < e.waterM3)
    (hv : e.vistoriaAttests = true) : indicio e = true := by
  simp [indicio, hv]

/-- Facts relevant to the exceptions of art. 3. -/
structure ExceptionFacts where
  holidayHome : Bool                 -- a)
  certifiedRehabWorks : Bool         -- b) during works certified by the municipality
  completionOrLicence : Option Date  -- c) date of completion of construction or use licence
  resaleAcquisition : Option Date    -- d) acquisition for resale with IMT exemption (CIMT arts. 7/8)
  emigrantResidence : Bool           -- e)
  publicServiceAbroad : Bool         -- f)
  touristOrLocalLodging : Bool       -- g)
  objectiveImpediment : Bool         -- h) duly proven impediment explaining low consumption

/-- Source: DL 159/2006 [decreto] art. 3 (vigor 2023-10-07). The building is excepted on `today` if any of a)–h) holds; c) completion/licence less than one year ago; d) within one year of the acquisition for resale. -/
def excepted (x : ExceptionFacts) (today : Date) : Bool :=
  x.holidayHome || x.certifiedRehabWorks ||
  (match x.completionOrLicence with
    | some c => decide (today < plusOneYear c)
    | none => false) ||
  (match x.resaleAcquisition with
    | some a => decide (today < plusOneYear a)
    | none => false) ||
  x.emigrantResidence || x.publicServiceAbroad || x.touristOrLocalLodging || x.objectiveImpediment

/-- Source: DL 159/2006 [decreto] art. 2 n.º 1 (vigor 2019-05-22). A building or fraction vacant for one year (established fact, start date of the vacancy) is devoluto, unless excepted under art. 3. -/
def devoluto (vacantSince : Option Date) (x : ExceptionFacts) (today : Date) : Bool :=
  match vacantSince with
  | some s => decide (plusOneYear s ≤ today) && !excepted x today
  | none => false

theorem dl159_exception_blocks (v : Option Date) (x : ExceptionFacts) (t : Date)
    (h : excepted x t = true) : devoluto v x t = false := by
  cases v <;> simp [devoluto, h]

/-- Source: DL 159/2006 [decreto] art. 2-A n.ºs 1-4 (vigor 2019-05-22). Basis for delimiting an urban-pressure zone: the joint analysis of the annex indicators showing significant difficulty of access to housing, or (n.º 4) an ARU/ORU basis aiming at more housing or recognising scarcity; delimitation by the assembleia municipal on proposal of the câmara. -/
def zpuDelimitable (indicatorAnalysisShowsPressure aruHousingBasis proposalByCamara
    approvedByAssembleia : Bool) : Bool :=
  (indicatorAnalysisShowsPressure || aruHousingBasis) && proposalByCamara && approvedByAssembleia

/-- Source: DL 159/2006 [decreto] art. 2-A n.º 5 (vigor 2019-05-22). The delimitation lasts five years (counted here from the publication of the aviso), unless extended or altered. -/
def zpuInForce (published today : Date) (extendedUntil : Option Date) : Bool :=
  decide (published ≤ today) &&
    (decide (today < ⟨published.y + 5, published.m, published.d⟩) ||
      match extendedUntil with
      | some e => decide (today ≤ e)
      | none => false)

/-- Source: DL 159/2006 [decreto] art. 5 n.ºs 2-3 (vigor 2023-10-07). Utilities must send the municipalities, by 1 October of each year, the list of absent contracts / consumption / low consumption per building, electronically, including each building's matrix identification. -/
def utilityListCompliant (year : Nat) (sent : Option Date) (electronic withMatrixIds : Bool) : Bool :=
  match sent with
  | some d => decide (d ≤ ⟨year, 10, 1⟩) && electronic && withMatrixIds
  | none => false

/-! ## DL 43/2006 — postage reimbursement -/

/-- Source: DL 43/2006 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The application by the publisher/distributor of a general-information periodical must attach one copy of each of the last three editions and a copy of the classification. -/
def authApplicationComplete (lastThreeEditionsAttached classificationAttached : Bool) : Bool :=
  lastThreeEditionsAttached && classificationAttached

/-- Source: DL 43/2006 [corpo] art. 5 n.º 2 (vigor 1900-01-01). The authorisation is issued within ten days (elapsed count under the applicable counting rule). -/
def authTimely (daysElapsed : Nat) : Bool := decide (daysElapsed ≤ 10)

/-- Source: DL 43/2006 [corpo] art. 5 n.ºs 2-3 (vigor 1900-01-01). The authorisation takes effect retroactively from the date the last instructing document was filed; reimbursement of expedition costs requires it. -/
def reimbursableFrom (authorised : Bool) (lastDocument : Date) : Option Date :=
  if authorised then some lastDocument else none

/-- Source: DL 43/2006 [corpo] art. 19 (vigor 1900-01-01). Accessory privation of the right to reimbursement for no more than two years (24 months). -/
def dl43PrivationLawful (months : Nat) : Bool := decide (months ≤ 24)

/-! ## DL 40/2006 — ramp inspections -/

/-- Source: DL 40/2006 [decreto] art. 2 n.º 2 (vigor 1900-01-01). In scope unless a State aircraft (Chicago Convention), or an aircraft with MTOW below 5 700 kg not engaged in commercial air transport. -/
def dl40InScope (stateAircraft : Bool) (mtowKg : Nat) (commercialAirTransport : Bool) : Bool :=
  !stateAircraft && !(decide (mtowKg < 5700) && !commercialAirTransport)

theorem dl40_boundary_5700 : dl40InScope false 5700 false = true := by decide

/-! ## DL 34/2009 — exceptional procurement regime -/

/-- Source: DL 34/2009 [decreto] art. 11 n.º 1 (vigor 2010-06-12). The exceptional regime applies to procedures whose decision to contract is taken up to 2010-12-31. -/
def dl34RegimeApplies (decision : Date) : Bool := decide (decision ≤ ⟨2010, 12, 31⟩)

/-- Source: DL 34/2009 [decreto] art. 11 n.º 2 (vigor 2010-06-12). Its ajuste directo applies only to decisions to contract up to 2009-12-31. -/
def dl34AjusteApplies (decision : Date) : Bool := decide (decision ≤ ⟨2009, 12, 31⟩)

theorem dl34_ajuste_window_strict :
    (∀ d, dl34AjusteApplies d = true → dl34RegimeApplies d = true) ∧
    dl34RegimeApplies ⟨2010, 6, 1⟩ = true ∧ dl34AjusteApplies ⟨2010, 6, 1⟩ = false := by
  refine ⟨?_, by decide, by decide⟩
  intro d h
  simp only [dl34AjusteApplies, dl34RegimeApplies, decide_eq_true_eq] at *
  show d.key ≤ Date.key ⟨2010, 12, 31⟩
  have : d.key ≤ Date.key ⟨2009, 12, 31⟩ := h
  simp only [Date.key] at *
  omega

/-- Source: DL 34/2009 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). Restricted procedure with JOUE notice: the application period may be shortened to no less than 15 days from sending the notice (10 if prepared and sent electronically); not available for public-works concessions (`none` = no reduced minimum). -/
def dl34MinApplicationDays (joueNotice worksConcession electronic : Bool) : Option Nat :=
  if joueNotice && !worksConcession then some (if electronic then 10 else 15) else none

/-- Source: DL 34/2009 [decreto] art. 3 n.ºs 3-4 (vigor 1900-01-01). Tender period not less than 10 days from the invitation, in the art. 3 procedure (JOUE notice) and also for works contracts whose notice is not published in the JOUE. -/
def dl34MinTenderDays (joueNotice worksContract : Bool) : Option Nat :=
  if joueNotice || worksContract then some 10 else none

/-- Contract kinds relevant to art. 5. -/
inductive Kind34 | works | goodsOrServices | worksConcession
  deriving DecidableEq, Repr

/-- Source: DL 34/2009 [decreto] art. 5 n.ºs 1-3 (vigor 2010-06-12). Ajuste directo allowed: works below the Directive 2004/18/CE art. 7 c) threshold; goods/services below the art. 7 b) threshold; energy-efficiency works or works concessions in public buildings only below 2 000 000 €. -/
def dl34AjusteAllowed (k : Kind34) (energyEfficiency : Bool) (value thrC thrB : Cents)
    (concessionBaseAllowed : Bool) : Bool :=
  match k with
  | .works => decide (value < thrC) && (!energyEfficiency || decide (value < 200000000))
  | .goodsOrServices => decide (value < thrB)
  | .worksConcession => concessionBaseAllowed && (!energyEfficiency || decide (value < 200000000))

theorem dl34_energy_cap (k : Kind34) (v c b : Cents) (cb : Bool) (hk : k ≠ .goodsOrServices)
    (h : dl34AjusteAllowed k true v c b cb = true) : v < 200000000 := by
  cases k with
  | goodsOrServices => exact absurd rfl hk
  | works =>
    simp [dl34AjusteAllowed] at h
    exact h.2
  | worksConcession =>
    simp [dl34AjusteAllowed] at h
    exact h.2

/-- Source: DL 34/2009 [decreto] art. 7 (vigor 1900-01-01). Prior hearing of candidates and tenderers (CCP arts. 185, 147, 162 n.º 1) lasts at least three working days under this regime. -/
def dl34HearingOk (workingDays : Nat) : Bool := decide (3 ≤ workingDays)

/-! ## DL 10/2009 — mandatory sports insurance -/

/-- Source: DL 10/2009 [corpo] art. 21 n.ºs 1-2 (vigor 1900-01-01). Coima frame for lacking mandatory sports insurance: 500–3 000 € per uninsured agent; negligence halves both limits. -/
def dl10Frame (uninsured : Nat) (negligence : Bool) : Frame :=
  let n : Int := uninsured
  if negligence then ⟨n * 25000, n * 150000⟩ else ⟨n * 50000, n * 300000⟩

theorem dl10_negligence_half (n : Nat) :
    (dl10Frame n false).min = 2 * (dl10Frame n true).min ∧
    (dl10Frame n false).max = 2 * (dl10Frame n true).max := by
  show (n : Int) * 50000 = 2 * ((n : Int) * 25000) ∧ (n : Int) * 300000 = 2 * ((n : Int) * 150000)
  constructor <;> omega

/-- Recipients of the coima proceeds under DL 10/2009. -/
inductive Recipient10 | estado | autuante | instrutora
  deriving DecidableEq, Repr

/-- Source: DL 10/2009 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Share of coima proceeds: 60 % State, 10 % entity that drew up the auto, 30 % instructing entity (IDP, I. P.). -/
def dl10Share : Recipient10 → Rate
  | .estado => 60000
  | .autuante => 10000
  | .instrutora => 30000

theorem dl10_proceeds_total :
    dl10Share .estado + dl10Share .autuante + dl10Share .instrutora = 100000 := by decide

/-! ## DL 196/2012 — II, I. P. intermediate managers -/

inductive Cargo196 | diretorDepartamento | diretorUnidade | secretarioCD
  deriving DecidableEq, Repr

/-- Source: DL 196/2012 [corpo] art. 13 n.ºs 1-2 (vigor 2026-07-29). Grade: department director is 1st grade; unit directors and the secretary are 2nd grade. -/
def grade196 : Cargo196 → Nat
  | .diretorDepartamento => 1
  | _ => 2

/-- Source: DL 196/2012 [corpo] art. 13 n.º 3 (vigor 2026-07-29). Percentage of the vogal's total pay: up to 75 % (department), up to 65 % (unit), exactly 50 % (secretary). -/
def pct196 : Cargo196 → Rate
  | .diretorDepartamento => 75000
  | .diretorUnidade => 65000
  | .secretarioCD => 50000

/-- Source: DL 196/2012 [corpo] art. 13 n.ºs 3-5 (vigor 2026-07-29). Pay is lawful if, all components included, it is the despacho value (directors) within the cap, or exactly 50 % of the vogal's total pay (secretary). -/
def pay196Lawful (c : Cargo196) (vogalTotal pay despachoValue : Cents) : Bool :=
  match c with
  | .secretarioCD => decide (pay * 100000 = vogalTotal * pct196 c)
  | _ => decide (pay = despachoValue) && decide (pay * 100000 ≤ vogalTotal * pct196 c)

theorem dl196_caps_ordered :
    pct196 .secretarioCD < pct196 .diretorUnidade ∧
    pct196 .diretorUnidade < pct196 .diretorDepartamento := by decide

/-- Source: DL 196/2012 [corpo] art. 14 (vigor 1900-01-01). Eligibility for intermediate-management competitions: indefinite public employee of the II technical career or open-ended employment contract with II; licenciatura; aptitude (judgment); at least 6 (1st grade) or 4 (2nd grade) years' experience. -/
def eligible196 (grade : Nat) (indefinitePublicTech openEndedContract licenciatura aptitude : Bool)
    (yearsExperience : Nat) : Bool :=
  (indefinitePublicTech || openEndedContract) && licenciatura && aptitude &&
    decide ((if grade = 1 then 6 else 4) ≤ yearsExperience)

theorem dl196_grade1_imp_grade2 (p o l a : Bool) (y : Nat)
    (h : eligible196 1 p o l a y = true) : eligible196 2 p o l a y = true := by
  simp only [eligible196, Bool.and_eq_true, decide_eq_true_eq, if_true] at *
  refine ⟨h.1, ?_⟩
  simp
  omega

end Law.Acts.Varios.P1889
