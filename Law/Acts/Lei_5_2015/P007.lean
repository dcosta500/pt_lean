import Law.Common
import Law.Prazos.Counting

/-!
# Lei 5/2015 (rough diamonds, Kimberley Process) — batch 007: arts. 6, 7, 12, 15, 16, 22, 25, 26, 27, 28, 29, 33

## Articles formalized
* art. 6: licence issued within five business days of receipt of the art. 5 request; 30-day duty to communicate
  changes of managers / name, legal form, seat / cessation; criminal records attached for a change of managers.
* art. 7: idoneity (insolvency in the last five years or pending, liquidation etc., save a special recovery plan;
  final convictions for the listed crimes punishable with more than six months; extended to managers; convictions
  stop counting on definitive cancellation of the registry entry; supervening lapse of the licence back-dated).
* art. 12: five-year record keeping and its content, who pays the expert's costs, extension to private carriers.
* art. 15: completeness of the exam application (incl. at least five years of experience) and the composition of
  the five-member exam commission.
* art. 16: five-year appointment followed by reassessment; ratification by the INCM board.
* art. 22: insurance / guarantee of at least 200 000 €, updated each year by the previous year's CPI when positive.
* art. 25: the crime of smuggling rough diamonds (3 to 8 years), attempt, mandatory forfeiture.
* art. 26: classification of the economic contra-ordenações (muito grave / grave), the 15 000 €–75 000 € coima of
  n.º 3 and its scope, the accessory sanctions of n.º 4 (interdiction up to two years).
* art. 27: allocation of instruction/decision competence (ASAE / AT) by alínea of art. 26 n.º 1.
* art. 28: destination of the coima proceeds (RJCE split; n.º 3 coimas to the AT).
* art. 29: who sells seized / forfeited diamonds; 85 % / 15 % split of the net proceeds.
* art. 33: 20 % / 80 % AT/INCM split of the certificate fee; who bears certificate costs; prior payment of the exam fee.

## Modelling choices and readings
* Day counting: business days are a predicate `bd : Nat → Bool` on day numbers (`Date.toDays`), counted with
  `Law.Prazos.addC` (day of receipt excluded). The art. 6 n.º 2 "30 dias" is counted with a predicate `count`
  as well, because the statute does not say whether they are calendar or business days.
* "Nos últimos cinco anos" / "por um período de cinco anos" / "nomeados por cinco anos": calendar years from the
  triggering date, with 29 February clamped to 28 February (`addYears`). The art. 12 retention period is read as
  running from the date of each operation (the text gives no start).
* art. 7 n.º 2 b) "puníveis com pena de prisão superior a seis meses": the abstract maximum of the offence, in months,
  is an input; the "salvo ... plano especial de recuperação" proviso is read as qualifying all of alínea a).
* art. 22 n.º 2: each update multiplies by (1 + CPI) when the CPI is positive; the statute gives no rounding, so the
  update is floored to the cent (stated here). The first year to which the update applies is not stated: the CPI list
  is an input starting with the first relevant year.
* Judgments (gravity and culpability under art. 26 n.º 4, correct instruction under art. 15 n.º 2) are Bool inputs.

## Findings
* Art. 26 n.º 3 and art. 25 (depends on the reading): n.º 3 fines the conduct of art. 25 n.ºs 1-2
  with 15 000 € to 75 000 € only «se o valor da prestação tributária em falta for igual ou inferior
  a 15 000 euros ou, não havendo lugar a prestação tributária, a mercadoria objeto da infração for
  de valor aduaneiro igual ou inferior a 50 000 euros, se pena mais grave lhe não couber». Art. 25
  makes the same conduct a crime (3 to 8 years) with no value threshold and says nothing on
  negligence.
  (i) Intentional conduct (`n3_misses_dolo_if_always_crime`). If art. 25 covers every value, the
  crime prevails (RGCO art. 20 and, in n.º 3, «se pena mais grave lhe não couber por força de outra
  disposição legal») and n.º 3 reaches only negligence. In the other reading n.º 3 is a special rule
  for low values: its «quando cometida a título de negligência» supposes that the contra-ordenação
  can also be committed with intent.
  (ii) Negligence above the thresholds (`lei5_alone_negligent_high_value_unsanctioned`,
  `lei5_alone_negligence_inverted`). Within Lei 5/2015 alone it is neither crime (CP art. 13) nor
  contra-ordenação, while the same negligence on a smaller consignment is fined. But art. 30
  applies the RGIT (Lei 15/2001) to the crimes of art. 25, «subsidiariamente», and to the
  contra-ordenação of n.º 3, and RGIT art. 108 n.º 1 fines the facts of its arts. 92, 93 and 95
  «independentemente destes valores, sempre que forem praticados a título de negligência», with
  «coima de (euro) 250 a (euro) 165 000». If that covers rough diamonds without a valid
  certificate, the gap disappears. If it covers only what those articles describe (e.g. goods not
  presented to customs), the gap remains for diamonds that are declared but lack the certificate.
  The value thresholds are those of RGIT art. 92, where the crime has a value floor; art. 25 has
  none.

## Notes (not findings)
* art. 26 n.º 2 a) sanctions «a não comunicação das circunstâncias previstas no n.º 2 do artigo 7.º», but art. 7 n.º 2
  imposes no communication duty (it defines inidoneity); the communication duty with a deadline is art. 6 n.º 2,
  which no alínea of art. 26 sanctions. Possibly intended as a duty to report supervening inidoneity; left as note.
* art. 27 (vigor 1900-01-01, original text) allocates competence by alíneas a) to h) and i) of art. 26 n.º 1, but in
  the current art. 26 (vigor 2021-07-28) alíneas d) to i) are revoked: the AT's only allocated alínea no longer exists
  (`at_competence_only_revoked`), and art. 27 says nothing on the n.º 2 offences or on n.º 3, whose proceeds art. 28
  n.º 3 gives to the AT. Presumably the RJCE fills the gap for n.ºs 1-2 (not read); a stale cross-reference.
* art. 26: practising with a suspended or banned title is muito grave (n.º 1 b)) while practising with no title at all
  is only grave (n.º 2 c)) — `untitled_milder_than_suspended`; a policy choice, noted.
* art. 7 n.º 2 b) vii) lists only «Crimes tributários ou aduaneiros previstos no Regime Geral das
  Infrações Tributárias (RGIT)»; whether a conviction under art. 25 of this law («crime aduaneiro
  de contrabando») disqualifies depends on whether that qualification places it among the RGIT
  crimes (`Crime.listed` has a flag for the reading; `art25_disqualifies_iff_reading`).
* art. 22 n.ºs 3-4 (EU recognition, exhibition on request) are Bool inputs.

## Left out
* art. 33 n.ºs 1, 3-8: the amounts, costs and conditions, which the law leaves to portarias; only
  the split, the payer and the prior payment are formalized.
-/

namespace Law.Acts.Lei_5_2015.P007

open Law

/-- Calendar years later, 29 February clamped to 28 February. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ## Art. 6 — licence issue and communications -/

/-- Source: Lei 5/2015 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Last day (day number) on which the licence must be
issued: five business days (`bd`) counted from receipt of the art. 5 request. -/
def licenceDeadline (bd : Nat → Bool) (receipt : Nat) : Nat := Prazos.addC bd receipt 5

/-- Source: Lei 5/2015 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Whether a licence issued on day `issued` met the
five-business-day period. -/
def licenceOnTime (bd : Nat → Bool) (receipt issued : Nat) : Bool := issued ≤ licenceDeadline bd receipt

/-- The business-day period never ends before five calendar days have passed. -/
theorem licenceDeadline_ge (bd : Nat → Bool) (receipt : Nat) : receipt + 5 ≤ licenceDeadline bd receipt :=
  Prazos.addC_ge bd receipt 5

/-- The situations of art. 6 n.º 2 a)-c). -/
inductive Change
  | managers       -- a) administradores, diretores ou gerentes
  | identity       -- b) denominação, natureza jurídica, sede ou domicílio fiscal
  | cessation      -- c) cessação da atividade
  deriving DecidableEq, Repr

/-- A communication to the DGAE (day numbers). -/
structure Communication where
  change : Change
  verifiedOn : Nat
  sentOn : Option Nat
  withCriminalRecords : Bool
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Last day to communicate: 30 days (counted with
`count`) after the situation occurred. -/
def commDeadline (count : Nat → Bool) (verifiedOn : Nat) : Nat := Prazos.addC count verifiedOn 30

/-- Source: Lei 5/2015 [corpo] art. 6 n.ºs 2-3 (vigor 1900-01-01). A licence holder complied: communication sent within
the period and, for a change of managers (alínea a)), accompanied by their criminal-record certificates. -/
def commCompliant (count : Nat → Bool) (c : Communication) : Bool :=
  match c.sentOn with
  | none => false
  | some s =>
      decide (s ≤ commDeadline count c.verifiedOn) && (c.change != .managers || c.withCriminalRecords)

/-! ## Art. 7 — idoneity -/

/-- Crimes of art. 7 n.º 2 b) i)-vii). `smuggling25` is the crime of art. 25 of this law. -/
inductive Crime
  | patrimonio | estupefacientes | branqueamento | corrupcao | falsificacao | traficoInfluencia
  | rgitTributarioAduaneiro | smuggling25 | other
  deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 7 n.º 2 b) (vigor 1900-01-01). Listed crimes; `art25AsRgit` is the reading under
which the art. 25 «crime aduaneiro de contrabando» counts as a customs crime «previsto no RGIT» (vii)). -/
def Crime.listed (art25AsRgit : Bool) : Crime → Bool
  | .other => false
  | .smuggling25 => art25AsRgit
  | _ => true

structure Conviction where
  crime : Crime
  final : Bool              -- com trânsito em julgado, in Portugal or abroad
  maxPrisonMonths : Nat     -- abstract maximum of the offence
  registryCancelled : Bool  -- n.º 4: definitive cancellation of the entry
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 7 n.º 2 b) and n.º 4 (vigor 1900-01-01). A conviction disqualifies: listed crime,
final, punishable with more than six months' prison, entry not definitively cancelled. -/
def Conviction.disqualifies (r : Bool) (c : Conviction) : Bool :=
  c.crime.listed r && c.final && decide (6 < c.maxPrisonMonths) && !c.registryCancelled

structure Person where
  insolventOn : Option Date       -- judicial declaration of insolvency
  inLiquidation : Bool            -- liquidation, dissolution, cessation, preventive means, analogous
  insolvencyPending : Bool        -- the respective proceedings pending
  recoveryPlan : Bool             -- covered by a special recovery plan
  convictions : List Conviction
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 7 n.º 2 a) (vigor 1900-01-01). Insolvency-type circumstance on `today`
(declared in the last five years, liquidation etc., or pending), unless a special recovery plan applies. -/
def Person.insolvencyBar (today : Date) (p : Person) : Bool :=
  let recent := match p.insolventOn with
    | none => false
    | some d => decide (d ≤ today) && decide (today < addYears d 5)
  (recent || p.inLiquidation || p.insolvencyPending) && !p.recoveryPlan

/-- Source: Lei 5/2015 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Some circumstance of n.º 2 holds for the person. -/
def Person.disqualified (r : Bool) (today : Date) (p : Person) : Bool :=
  p.insolvencyBar today || p.convictions.any (·.disqualifies r)

/-- Source: Lei 5/2015 [corpo] art. 7 n.ºs 1-3 (vigor 1900-01-01). The operator is idóneo iff no circumstance holds
for it or for any of its administradores, diretores ou gerentes. -/
def idoneo (r : Bool) (today : Date) (operator : Person) (managers : List Person) : Bool :=
  !operator.disqualified r today && managers.all (fun m => !m.disqualified r today)

/-- Source: Lei 5/2015 [corpo] art. 7 n.º 5 (vigor 1900-01-01). The licence lapses as from the date of the circumstance
causing inidoneity (`lostOn`), whenever it is detected. -/
def licenceInForce (grantedOn : Date) (lostOn : Option Date) (t : Date) : Bool :=
  decide (grantedOn ≤ t) && match lostOn with
    | none => true
    | some d => decide (t < d)

/-- A single disqualified manager makes the operator non-idóneo, whatever the operator's own record. -/
theorem manager_taints (r : Bool) (today : Date) (op m : Person) (ms : List Person)
    (h : m.disqualified r today = true) : idoneo r today op (m :: ms) = false := by
  simp [idoneo, List.all_cons, h]

/-- The two readings of n.º 2 b) vii) differ exactly on art. 25 convictions. -/
theorem art25_disqualifies_iff_reading (r : Bool) (c : Conviction) (hc : c.crime = .smuggling25)
    (hf : c.final = true) (hm : 6 < c.maxPrisonMonths) (hn : c.registryCancelled = false) :
    c.disqualifies r = r := by
  cases r <;> simp [Conviction.disqualifies, Crime.listed, hc, hf, hm, hn]

/-! ## Art. 12 — operators' obligations -/

/-- Source: Lei 5/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A record still has to be kept on `today`: five years
from the operation (read as the start of the period). -/
def mustKeep (operationOn today : Date) : Bool := decide (today < addYears operationOn 5)

structure Record12 where
  names : Bool           -- clients and suppliers
  customsDeclNo : Bool
  certificateNo : Bool
  certificateCopy : Bool -- copy of the art. 9 n.º 3 certificate
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Required content of each record. -/
def Record12.complete (x : Record12) : Bool := x.names && x.customsDeclNo && x.certificateNo && x.certificateCopy

inductive Direction | importacao | exportacao deriving DecidableEq, Repr
inductive Payer | importer | exporter deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Who pays the expert's costs for examining the
certificate. -/
def expertCostPayer : Direction → Payer
  | .importacao => .importer
  | .exportacao => .exporter

/-- Source: Lei 5/2015 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Who is bound by n.ºs 1-2: operators in the activity
and private individuals carrying rough diamonds from third countries. -/
def boundBy12 (operator privateCarrierFromThirdCountry : Bool) : Bool :=
  operator || privateCarrierFromThirdCountry

/-! ## Art. 15 — exam application and commission -/

structure ExamApplication where
  electronic : Bool
  criminalRecord : Bool
  idoneityDeclaration : Bool
  ophthalmologistDeclaration : Bool
  experienceYears : Nat
  experienceOriginalDocs : Bool
  trainingDocs : Bool
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Application correctly instructed: electronic, with
elements a)-e), including at least five years of professional experience in rough-diamond appraisal. -/
def ExamApplication.complete (a : ExamApplication) : Bool :=
  a.electronic && a.criminalRecord && a.idoneityDeclaration && a.ophthalmologistDeclaration &&
    decide (5 ≤ a.experienceYears) && a.experienceOriginalDocs && a.trainingDocs

structure Commission where
  presidentGemologist : Bool
  presidentDegree : Bool
  incmEffective : Nat
  incmSubstitutes : Nat
  atEffective : Nat
  atSubstitutes : Nat
  deriving Repr

/-- Source: Lei 5/2015 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Lawful composition: a gemologist president with a
recognised university degree (INCM), two effective and two substitute members each from the INCM and the AT. -/
def Commission.valid (c : Commission) : Bool :=
  c.presidentGemologist && c.presidentDegree && c.incmEffective == 2 && c.incmSubstitutes == 2 &&
    c.atEffective == 2 && c.atSubstitutes == 2

/-- Source: Lei 5/2015 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The commission is constituted only after correct
instruction and the other legal requirements. -/
def commissionMayBeConstituted (a : ExamApplication) (otherRequirements : Bool) : Bool :=
  a.complete && otherRequirements

/-- A valid commission has five effective members, three of them designated by the INCM. -/
theorem commission_five_incm_majority (c : Commission) (h : c.valid = true) :
    1 + c.incmEffective + c.atEffective = 5 ∧ 1 + c.incmEffective > c.atEffective := by
  simp [Commission.valid] at h
  omega

/-! ## Art. 16 — appointment and reassessment -/

/-- Source: Lei 5/2015 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Experts are appointed for five years; from the end
of that term their knowledge must be reassessed. -/
def reassessmentDue (appointedOn today : Date) : Bool := decide (addYears appointedOn 5 ≤ today)

/-- Source: Lei 5/2015 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The commission's ranking takes effect only once
ratified by the INCM board of directors. -/
def rankingEffective (ranked boardRatified : Bool) : Bool := ranked && boardRatified

/-! ## Art. 22 — civil-liability insurance -/

/-- Source: Lei 5/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Base minimum cover: 200 000 €. -/
def baseMinCover : Cents := 20000000

/-- Source: Lei 5/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). One annual update by the previous year's CPI
(milli-percent), only when positive; floored to the cent. -/
def updateCover (m : Cents) (cpi : Rate) : Cents := if 0 < cpi then m + m * cpi / 100000 else m

/-- Source: Lei 5/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Minimum cover after the successive annual updates. -/
def minCover (cpis : List Rate) : Cents := cpis.foldl updateCover baseMinCover

/-- Source: Lei 5/2015 [corpo] art. 22 n.ºs 1-3 (vigor 1900-01-01). The expert's cover is sufficient (an EU/EEA
instrument counts when recognised under art. 13 of DL 92/2010, an input). -/
def coverOk (cpis : List Rate) (cover : Cents) (hasInstrument : Bool) : Bool :=
  hasInstrument && decide (minCover cpis ≤ cover)

theorem updateCover_ge (m : Int) (cpi : Int) (hm : 0 ≤ m) : m ≤ updateCover m cpi := by
  unfold updateCover
  split
  · rename_i hc
    have h1 : 0 ≤ m * cpi := Int.mul_nonneg hm (Int.le_of_lt hc)
    have h2 : 0 ≤ m * cpi / 100000 := Int.ediv_nonneg h1 (by decide)
    exact Int.le_add_of_nonneg_right h2
  · exact Int.le_refl m

theorem foldl_ge (l : List Int) (m : Int) (hm : 0 ≤ m) : m ≤ l.foldl updateCover m := by
  induction l generalizing m with
  | nil => exact Int.le_refl m
  | cons c t ih =>
    simp only [List.foldl_cons]
    have h1 := updateCover_ge m c hm
    exact Int.le_trans h1 (ih _ (Int.le_trans hm h1))

/-- The minimum never falls below 200 000 € (negative CPI years are skipped, not applied). -/
theorem minCover_ge_base (cpis : List Rate) : baseMinCover ≤ minCover cpis :=
  foldl_ge cpis baseMinCover (by decide)

/-- Each further year never lowers the minimum. -/
theorem minCover_mono (cpis : List Rate) (c : Rate) : minCover cpis ≤ minCover (cpis ++ [c]) := by
  unfold minCover
  rw [List.foldl_append]
  simp only [List.foldl_cons, List.foldl_nil]
  exact updateCover_ge _ c (Int.le_trans (by decide) (foldl_ge cpis baseMinCover (by decide)))

/-! ## Art. 25 — smuggling of rough diamonds -/

/-- Conducts of art. 25 n.ºs 1-2. -/
inductive Conduct25
  | importa | exporta | oferece | poeAVenda | vende | cede | recebe | compra | transporta | fazTransitar
  | detemIlicitamente
  deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 25 n.ºs 1-2 (vigor 1900-01-01). Any listed conduct is the crime when the diamonds
are not accompanied by a valid certificate of the competent KP authority. -/
def smuggling25 (_c : Conduct25) (validKPCertificate : Bool) : Bool := !validKPCertificate

/-- Source: Lei 5/2015 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Prison frame in months: 3 to 8 years. -/
def frame25 : Nat × Nat := (36, 96)

/-- Source: Lei 5/2015 [corpo] art. 25 n.ºs 3-4 (vigor 1900-01-01). Attempt is punishable; a conviction under n.ºs 1-2
always entails forfeiture of the diamonds to the State. -/
def forfeiture25 (convicted : Bool) (_attemptOnly : Bool) : Bool := convicted

/-! ## Art. 26 — contra-ordenações -/

inductive Offence
  | noLicence                 -- n.º 1 a)
  | expertSuspendedOrBanned   -- n.º 1 b)
  | expertNoInsurance         -- n.º 1 c)
  | notCommunicated7          -- n.º 2 a)
  | records12                 -- n.º 2 b)
  | expertNoTitle             -- n.º 2 c)
  | expert14                  -- n.º 2 d)
  | expert19                  -- n.º 2 e)
  deriving DecidableEq, Repr

inductive Grav | grave | muitoGrave deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 26 n.ºs 1-2 (vigor 2021-07-28). Classification of the economic contra-ordenações
(punished under the RJCE). -/
def classify : Offence → Grav
  | .noLicence | .expertSuspendedOrBanned | .expertNoInsurance => .muitoGrave
  | _ => .grave

/-- Practising with no title at all is classed lower than practising with a suspended or banned one. -/
theorem untitled_milder_than_suspended :
    classify .expertNoTitle = .grave ∧ classify .expertSuspendedOrBanned = .muitoGrave := ⟨rfl, rfl⟩

inductive Culpa | dolo | negligencia deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 3 (vigor 2021-07-28). Coima frame in cents: 15 000 € to 75 000 €. -/
def coima26n3 : Cents × Cents := (1500000, 7500000)

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 3 (vigor 2021-07-28). Value condition: missing tax ≤ 15 000 € or, where no
tax is due (`taxDue = none`), customs value ≤ 50 000 €. -/
def n3ValueScope (taxDue : Option Cents) (customsValue : Cents) : Bool :=
  match taxDue with
  | some t => decide (t ≤ 1500000)
  | none => decide (customsValue ≤ 5000000)

/-- Source: DL 48/1995 [corpo] art. 13 (vigor 1900-01-01). Only intentional facts are punishable unless the law
specially provides for negligence; art. 25 of Lei 5/2015 does not, so the crime requires dolo. -/
def crime25Applies (culpa : Culpa) (validKPCertificate : Bool) : Bool :=
  culpa == .dolo && !validKPCertificate

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 3 (vigor 2021-07-28). The n.º 3 coima applies to the art. 25 conduct within
the value scope, «se pena mais grave lhe não couber» (with DL 433/1982 [corpo] art. 20: crime prevails). -/
def coimaN3Applies (culpa : Culpa) (validKPCertificate : Bool) (taxDue : Option Cents) (customsValue : Cents) :
    Bool :=
  !validKPCertificate && n3ValueScope taxDue customsValue && !crime25Applies culpa validKPCertificate

/-- Combined outcome for art. 25 conduct under Lei 5/2015. -/
inductive Outcome | crime | coima | unsanctioned deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 20 (vigor 1900-01-01). Same fact both crime and contra-ordenação: punished as
crime. Outcome for diamonds moved without a valid certificate (art. 25, art. 26 n.º 3, CP art. 13). -/
def outcome (culpa : Culpa) (taxDue : Option Cents) (customsValue : Cents) : Outcome :=
  if crime25Applies culpa false then .crime
  else if coimaN3Applies culpa false taxDue customsValue then .coima
  else .unsanctioned

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 3 (vigor 2021-07-28). Negligent commission always entails forfeiture. -/
def forfeitureN3 (culpa : Culpa) (fined : Bool) : Bool := fined && culpa == .negligencia

/-- **Finding, depends on the reading.** If intentional conduct of any value is the crime of art.
25, the n.º 3 coima never applies to it. -/
theorem n3_misses_dolo_if_always_crime (v : Bool) (t : Option Cents) (x : Cents) :
    coimaN3Applies .dolo v t x = false := by
  cases v <;> simp [coimaN3Applies, crime25Applies]

/-- **Finding, depends on the reading.** Within Lei 5/2015 alone, negligent conduct above the value
thresholds is neither crime nor n.º 3 contra-ordenação. RGIT art. 108 n.º 1, which may apply through
art. 30, is not modelled. -/
theorem lei5_alone_negligent_high_value_unsanctioned (x : Cents) (hx : 5000000 < x) :
    outcome .negligencia none x = .unsanctioned := by
  have : ¬ x ≤ 5000000 := by unfold Cents at *; omega
  simp [outcome, crime25Applies, coimaN3Applies, n3ValueScope, this]

/-- **Finding, depends on the reading.** Within Lei 5/2015 alone, the same negligence is fined on a
small consignment and unsanctioned on a larger one. RGIT art. 108 n.º 1 is not modelled. -/
theorem lei5_alone_negligence_inverted (small large : Cents) (hs : small ≤ 5000000)
    (hl : 5000000 < large) :
    outcome .negligencia none small = .coima ∧ outcome .negligencia none large = .unsanctioned := by
  refine ⟨?_, lei5_alone_negligent_high_value_unsanctioned large hl⟩
  simp [outcome, crime25Applies, coimaN3Applies, n3ValueScope, hs]

/-- In the reading that the model takes, where art. 25 covers every value, intentional conduct is
the crime whatever the value. In the other reading n.º 3 is a special rule for low values (see the
finding). -/
theorem dolo_is_crime_if_art25_any_value (t : Option Cents) (x : Cents) :
    outcome .dolo t x = .crime := by
  simp [outcome, crime25Applies]

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 4 (vigor 2021-07-28). Accessory sanctions (licence or title revocation,
interdiction, forfeiture) may be imposed when gravity and culpability justify it; interdiction at most two years. -/
def accessoryOk (justified : Bool) (interdictionMonths : Nat) : Bool :=
  (justified || interdictionMonths == 0) && decide (interdictionMonths ≤ 24)

/-! ## Art. 27 — competence -/

inductive Alinea | a | b | c | d | e | f | g | h | i deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 26 n.º 1 (vigor 2021-07-28). Alíneas d) to i) of n.º 1 are revoked. -/
def revoked26n1 : Alinea → Bool
  | .a | .b | .c => false
  | _ => true

inductive Authority | asae | at deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 27 n.ºs 1-2 (vigor 1900-01-01). Instruction and decision: ASAE (inspector-general
decides) for alíneas a) to h) of art. 26 n.º 1, AT for alínea i). -/
def competent27 : Alinea → Authority
  | .i => .at
  | _ => .asae

/-- The AT's only art. 27 competence refers to a revoked alínea; every live alínea goes to the ASAE. -/
theorem at_competence_only_revoked (x : Alinea) (h : competent27 x = .at) : revoked26n1 x = true := by
  cases x <;> simp_all [competent27, revoked26n1]

/-! ## Art. 28 — destination of coimas -/

inductive CoimaKind | economic | n3 deriving DecidableEq, Repr
inductive Destination | rjceSplit | at deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 28 n.ºs 1 and 3 (vigor 2021-07-28). Economic contra-ordenações: split under the
RJCE; art. 26 n.º 3 coimas: to the AT. -/
def destination28 : CoimaKind → Destination
  | .economic => .rjceSplit
  | .n3 => .at

/-! ## Art. 29 — deposit and sale -/

inductive Seller | cgdWithAT | dgtf deriving DecidableEq, Repr

/-- Source: Lei 5/2015 [corpo] art. 29 n.ºs 1-2 (vigor 1900-01-01). Diamonds are deposited at the CGD; seized ones are
sold by the CGD with the AT, forfeited ones on the initiative of the DGTF. -/
def seller29 (forfeited : Bool) : Seller := if forfeited then .dgtf else .cgdWithAT

/-- Source: Lei 5/2015 [corpo] art. 29 n.º 3 (vigor 1900-01-01). Net proceeds of forfeited diamonds: 85 % to the
State, 15 % to the seizing entity (exact, in 10⁻⁵ cent). -/
def split29 (net : Cents) : Int × Int := (scaled net 85000, scaled net 15000)

theorem split29_total (net : Cents) : (split29 net).1 + (split29 net).2 = net * 100000 := by
  simp only [split29, scaled]; rw [← Int.mul_add]; rfl

/-! ## Art. 33 — fees -/

/-- Source: Lei 5/2015 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Certificate fee collected by the AT: 20 % AT,
80 % INCM (exact, in 10⁻⁵ cent). -/
def split33 (fee : Cents) : Int × Int := (scaled fee 20000, scaled fee 80000)

theorem split33_total (fee : Cents) : (split33 fee).1 + (split33 fee).2 = fee * 100000 := by
  simp only [split33, scaled]; rw [← Int.mul_add]; rfl

/-- Source: Lei 5/2015 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Certificate issue and validation costs are borne by
the importer or exporter. -/
def certificateCostPayer : Direction → Payer := expertCostPayer

/-- Source: Lei 5/2015 [corpo] art. 33 n.º 5 (vigor 1900-01-01). The exam and the reassessment test take place only
after prior payment of the fee. -/
def examMayTakePlace (feePaid : Bool) : Bool := feePaid

end Law.Acts.Lei_5_2015.P007
