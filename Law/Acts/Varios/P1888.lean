import Law.Common

/-!
# Varios batch 1888 — boilers, leasing, FAT, FGADM, Tribunal Constitucional staff, honey labelling

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 31/1984 [corpo] art. 10`: three-year mandate, cut short by revocation or substitution
  (`mandateEnd`, `inOffice`).
* `DL 136/1994 [corpo] art. 2` (scope: new liquid/gas hot-water boilers 4–400 kW and exclusions a)–f)),
  `art. 11` (coima frames, singular-person frame, liable parties, CE-marking measures), `art. 12` (split
  of coima proceeds 60/20/10/10), `art. 14` (transitional placing on the market until 1997-12-31).
* `DL 149/1995 [corpo] art. 6` (leasing term: 30-year cap, defaults 18 months / 7 years, economic-life
  guideline), `art. 10` (lessee duties/rights with a decidable condition: 15-day communication of a
  cession, authorisation requirements, restitution unless purchase).
* `DL 142/1999 [corpo] art. 1` (FAT guarantee triggers and exclusions), `art. 6` (annual update rule
  for work-accident pensions, with rounding), `art. 10` (≥ 75 % of excess financial income),
  `art. 12` (insurer exemption / FAT bears the shortfall).
* `DL 164/1999 [corpo] art. 3` (FGADM eligibility, 1 IAS cap per debtor, exclusion of
  institutionalised minors), `art. 5` (30 working days to reimburse, then coercive collection),
  `art. 9` (annual proof; 10-day court notice, else cessation), `art. 10` (30 days to restore unduly
  paid amounts, then debt certificate).
* `DL 545/1999 [corpo] art. 11` (three-year service commission, automatic renewal unless notice ≥ 30
  days before the end), `art. 15-A` (≤ 3 assessors, qualification, pay, two-year renewable
  commission, no overtime), `art. 26` (20 % availability supplement and its exclusions).
* `DL 114/2001 [corpo] art. 20` (arbitral commissions: 3 arbitrators, homologation, 30-day appeal),
  `art. 21` (coima frames, singular-person maximum), `art. 22` (proceeds 60/40).
* `DL 214/2003 [decreto] art. 4` (honey labelling: simple "mel", "Apenas para uso culinário",
  country-of-origin rules n.º 8, 11, 12), `art. 8` (accessory sanctions ≤ 2 years).
* `DL 167/2004 [decreto] art. 3` (protein = Kjeldahl N × 6,25; "quantidade significativa" = 15 % RDA).

## Modelling choices
* Escudo amounts kept in escudos (`Nat`), as written; no euro conversion is made.
* Rates in milli-percent (`Rate`). DL 142/1999 art. 6: "20 % da taxa de crescimento real do PIB" is
  pib/5, so the update is computed exactly as 5 × update (`updateX5`) and then rounded "até à primeira
  casa decimal" to the nearest 0,1 pp, half up (`pensionUpdate`); the rounding direction is a reading.
* Statutory judgments ("período presumível de utilização económica", "incapacidade económica
  objectivamente caracterizada", "reconhecido mérito") are `Bool` inputs.
* Day counts (calendar, working, judicial) are given as elapsed-day inputs where the counting rule
  is outside the article; DL 545/1999 art. 11 n.º 2 is done on dates.
* Negligence: neither DL 136/1994 art. 11 nor DL 114/2001 art. 21 distinguishes negligent maxima, so
  RGCO art. 17 n.º 4 (read from the DB, vigor 2002-01-01) halves the maximum (`negligentMax`).

## Theorems
* `updateX5_ge_ipc`: the pension update is never below the IPC; `updateX5_mono`: non-decreasing in PIB
  growth; `cliff_at_2pct`: a 0,5 pp jump between PIB growth 1,999 % and 2 %; `continuous_at_3pct`:
  no jump at 3 %; `floor_binds_iff`: inside band b) the 0,5 pp floor binds exactly when PIB growth
  ≤ 2,5 %.
* `dl136_singular_below_collective`: for every violation the singular-person frame is no harsher.
* `dl114_readings_differ`: for DL 114/2001 art. 21 n.º 2, the "replacement" reading would raise the
  singular maximum above the general maximum for b), c), d); under the "cap" reading (`singularMaxCap`)
  n.º 2 changes only a). Kept as a note, not a finding: the cap reading is the natural one.
* `dl136_split_total`, `dl114_split_total`: the proceeds splits add up to 100 %.
* `lease_term_le_cap`: the effective leasing term never exceeds 360 months.
* `mel_abbrev_always_5to7`: with 5–7 countries of origin (shares in basis points summing to 100 %,
  ordered) the "top four > 50 %" condition of art. 4 n.º 11 always holds; `mel_abbrev_fails_8_equal`:
  with 8 equal shares it fails.
* `transitional_spent`: DL 136/1994 art. 14 no longer permits anything at the DB snapshot date.
* `assessor_no_supplement`: the 15-A assessors receive no art. 26 supplement.

## Notes (not findings)
* DL 142/1999 art. 6 n.º 3 says "A actualização prevista no número anterior", but n.º 2 only defines
  the annual PIB variation; the update is in n.º 1. Harmless slip (the rule is unambiguous).
* DL 142/1999 art. 6 n.º 3 c): with negative IPC the "update" is negative; the article does not floor
  it at zero. Encoded as written.
* DL 164/1999 art. 10: the DB text ends with «»» and "2 - São revogados os n.os 4, 5 e 6 do artigo 5.º"
  — text of the amending act bled into the article (DB artefact); ignored.
* DL 214/2003 art. 4: there is no n.º 10 in the DB text (9 revoked, then 11), although n.º 13 cites
  "n.os 7, 8 e 10 a 12". Not formalized; treated as a DB/consolidation artefact.
* DL 167/2004 art. 3 a) lists both "Fibra" and "Fibras alimentares"; redundancy. "Quantidade
  significativa" read as ≥ 15 % of the RDA.
* DL 164/1999 art. 3 n.º 5 caps "por cada devedor": a minor with two defaulting debtors can receive up to
  2 IAS (`fgadmTotalCap`).
* DL 545/1999 art. 15-A n.º 8 and art. 11 n.º 3, DL 136/1994 art. 12 n.º 1, DL 114/2001 art. 22 n.os 1–2
  are competence rules; noted only.

## Findings
None.
-/

namespace Law.Acts.Varios.P1888

open Law

/-! ## DL 31/1984 art. 10 -/

/-- Source: DL 31/1984 [corpo] art. 10 (vigor 1900-01-01). "O mandato dos titulares dos órgãos é de 3
anos": nominal end of the mandate (same day and month, three years later). -/
def mandateEnd (start : Date) : Date := ⟨start.y + 3, start.m, start.d⟩

/-- Source: DL 31/1984 [corpo] art. 10 (vigor 1900-01-01). In office on `t` unless revoked by the
general meeting or freely substituted by the public party before `t`. -/
def inOffice (start t : Date) (revokedOrSubstitutedBefore : Bool) : Bool :=
  decide (start ≤ t) && decide (t < mandateEnd start) && !revokedOrSubstitutedBefore

/-! ## DL 136/1994 art. 2 — scope -/

/-- Input facts about a hot-water boiler; powers in watts. -/
structure Boiler where
  isNew : Bool
  liquidOrGasFuel : Bool
  nominalW : Nat
  usefulW : Nat
  multiFuelWithSolid : Bool      -- n.º 2 a)
  instantSanitary : Bool         -- n.º 2 b)
  atypicalFuel : Bool            -- n.º 2 c) (judgment: "divirjam significativamente")
  roomHeaterAccessoryWater : Bool -- n.º 2 d)
  gravityStorageOnly : Bool      -- n.º 2 e) design condition
  oneOff : Bool                  -- n.º 2 f)

/-- Source: DL 136/1994 [corpo] art. 2 n.º 2 (vigor 2010-03-30). The exclusions a)–f); e) only for useful
power "inferior a 6 kW". -/
def excluded (b : Boiler) : Bool :=
  b.multiFuelWithSolid || b.instantSanitary || b.atypicalFuel || b.roomHeaterAccessoryWater ||
    (b.gravityStorageOnly && decide (b.usefulW < 6000)) || b.oneOff

/-- Source: DL 136/1994 [corpo] art. 2 n.º 1 (vigor 2010-03-30). New liquid/gas boilers of nominal power
"igual ou superior a 4 kW e até 400 kW", minus the exclusions. -/
def inScope (b : Boiler) : Bool :=
  b.isNew && b.liquidOrGasFuel && decide (4000 ≤ b.nominalW) && decide (b.nominalW ≤ 400000) &&
    !excluded b

/-! ## DL 136/1994 art. 11 — coimas -/

inductive Dl136Violation | art8 | art5 | efficiencyRules
  deriving DecidableEq, Repr

/-- Source: DL 136/1994 [corpo] art. 11 n.º 1 and n.º 3 (vigor 1995-08-13). Coima frame (min, max) in
escudos; for a singular person n.º 3 sets 5 000$00 – 500 000$00. -/
def dl136Frame : Dl136Violation → Bool → Nat × Nat
  | _, true => (5000, 500000)
  | .art8, false => (100000, 1000000)
  | .art5, false => (250000, 1500000)
  | .efficiencyRules, false => (350000, 2000000)

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). "se a lei, relativamente ao montante
máximo, não distinguir o comportamento doloso do negligente, este só pode ser sancionado até metade
daquele montante". -/
def negligentMax (max : Nat) : Nat := max / 2

/-- Source: DL 136/1994 [corpo] art. 11 n.º 2 (vigor 1995-08-13). Negligence is punishable; the maximum
applicable, halved for negligence (RGCO art. 17 n.º 4). -/
def dl136Max (v : Dl136Violation) (singular negligent : Bool) : Nat :=
  if negligent then negligentMax (dl136Frame v singular).2 else (dl136Frame v singular).2

inductive Agent | manufacturer | importer | wholesaler | seller | other
  deriving DecidableEq, Repr

/-- Source: DL 136/1994 [corpo] art. 11 n.º 5 (vigor 1995-08-13). Who incurs the sanctions. -/
def dl136Liable : Agent → Bool
  | .other => false
  | _ => true

/-- Source: DL 136/1994 [corpo] art. 11 n.º 6 (vigor 1995-08-13). Improper CE marking (art. 8): the
manufacturer must restore conformity; restriction, prohibition or withdrawal if non-conformity persists. -/
def ceMarketMeasureAvailable (improperCeMarking nonConformityPersists : Bool) : Bool :=
  improperCeMarking && nonConformityPersists

theorem dl136_singular_below_collective (v : Dl136Violation) :
    (dl136Frame v true).2 ≤ (dl136Frame v false).2 ∧ (dl136Frame v true).1 ≤ (dl136Frame v false).1 := by
  cases v <;> decide

/-! ## DL 136/1994 art. 12 — proceeds -/

/-- Source: DL 136/1994 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Shares in milli-percent: State 60 %,
instructing service 20 %, IPQ 10 %, DGE 10 %. -/
def dl136Split : List Rate := [60000, 20000, 10000, 10000]

theorem dl136_split_total : dl136Split.foldl (· + ·) 0 = 100000 := by decide

/-! ## DL 136/1994 art. 14 — transitional -/

/-- Source: DL 136/1994 [corpo] art. 14 (vigor 1900-01-01). Appliances meeting the rules in force at
publication may be placed on the market and in service "até 31 de Dezembro de 1997". -/
def transitionalPlacingAllowed (meetsOldRules : Bool) (d : Date) : Bool :=
  meetsOldRules && decide (d ≤ ⟨1997, 12, 31⟩)

theorem transitional_spent (b : Bool) : transitionalPlacingAllowed b snapshot = false := by
  cases b <;> decide

/-! ## DL 149/1995 art. 6 — leasing term -/

/-- Source: DL 149/1995 [corpo] art. 6 n.º 2 and n.º 3 (vigor 2001-11-08). Effective term in months:
stipulated terms above 30 years are reduced to 30 years; without stipulation, 18 months (movables) or
7 years (immovables). -/
def leaseTermMonths (stipulated : Option Nat) (immovable : Bool) : Nat :=
  match stipulated with
  | some m => min m 360
  | none => if immovable then 84 else 18

/-- Source: DL 149/1995 [corpo] art. 6 n.º 1 (vigor 2001-11-08). For movables the term "não deve
ultrapassar" the presumed economic life (an input); no consequence is attached. -/
def exceedsEconomicLife (immovable : Bool) (termMonths economicLifeMonths : Nat) : Bool :=
  !immovable && decide (economicLifeMonths < termMonths)

theorem lease_term_le_cap (s : Option Nat) (i : Bool) : leaseTermMonths s i ≤ 360 := by
  cases s <;> cases i <;> simp [leaseTermMonths] <;> omega

/-! ## DL 149/1995 art. 10 — lessee -/

/-- Source: DL 149/1995 [corpo] art. 10 n.º 1 g) (vigor 1900-01-01). Ceding the enjoyment of the asset
(assignment, sub-lease, comodato) only if the law permits or the lessor authorises. -/
def cessionAllowed (lawPermits lessorAuthorises : Bool) : Bool := lawPermits || lessorAuthorises

/-- Source: DL 149/1995 [corpo] art. 10 n.º 1 h) (vigor 1900-01-01). The (permitted) cession must be
communicated to the lessor "dentro de 15 dias" (days counted from the cession). -/
def cessionCommunicatedOnTime (cession comm : Date) : Bool :=
  decide (cession.toDays ≤ comm.toDays) && decide (comm.toDays ≤ cession.toDays + 15)

/-- Source: DL 149/1995 [corpo] art. 10 n.º 1 d) and n.º 2 d) (vigor 1900-01-01). Different use or
location, and encumbering the lessee's right, require the lessor's authorisation (express for n.º 2 d)). -/
def needsLessorAuthorisation (changesUseOrLocation encumbersRight : Bool) : Bool :=
  changesUseOrLocation || encumbersRight

/-- Source: DL 149/1995 [corpo] art. 10 n.º 1 k) and n.º 2 f) (vigor 1900-01-01). At the end of the
contract the lessee restores the asset unless it opts to buy it at the stipulated price. -/
def mustRestore (optsToPurchase : Bool) : Bool := !optsToPurchase

/-! ## DL 142/1999 art. 1 — FAT -/

/-- Source: DL 142/1999 [corpo] art. 1 n.º 1 a) (vigor 2007-05-11). Guarantee triggered when the
responsible entity cannot pay for economic incapacity established in insolvency/recovery proceedings, or
for absence, disappearance or impossibility of identification. -/
def fatGuaranteeTriggered (incapacityInProceedings absentOrUnidentified : Bool) : Bool :=
  incapacityInProceedings || absentOrUnidentified

inductive FatItem | ct296Benefit | apparatus | nonPatrimonialDamages | lateInterest
  deriving DecidableEq, Repr

/-- Source: DL 142/1999 [corpo] art. 1 n.º 3, n.º 4 and n.º 6 (vigor 2007-05-11). Items covered by the
a) guarantee: CT art. 296 benefits and (only under a)) apparatus; never non-patrimonial damages or
late-payment interest. -/
def fatGuaranteeCovers : FatItem → Bool
  | .ct296Benefit => true
  | .apparatus => true
  | .nonPatrimonialDamages => false
  | .lateInterest => false

/-- Source: DL 142/1999 [corpo] art. 1 n.º 1 c) i) (vigor 2007-05-11). Reimbursement of pension updates:
permanent incapacity "igual ou superior a 30%" (percent) or death. -/
def fatReimbursesUpdate (incapacityPct : Nat) (death : Bool) : Bool :=
  death || decide (30 ≤ incapacityPct)

/-- Source: DL 142/1999 [corpo] art. 1 n.º 2 (vigor 2007-05-11). Additional twelfths: only accidents up
to the entry into force of the decree (a parameter). -/
def fatDuodecimosCovered (accident entryIntoForce : Date) : Bool := decide (accident ≤ entryIntoForce)

/-- Source: DL 142/1999 [corpo] art. 1 n.º 5 (vigor 2007-05-11). In cases of culpable conduct the FAT
answers only for what would be due without it. -/
def fatAmount (culpable : Bool) (dueWithFault dueWithoutFault : Cents) : Cents :=
  if culpable then dueWithoutFault else dueWithFault

/-! ## DL 142/1999 art. 6 — annual update -/

/-- Source: DL 142/1999 [corpo] art. 6 n.º 3 (vigor 2016-04-14). Five times the update (milli-percent),
from average real PIB growth `pib` and IPC `ipc`: ≥ 3 % → IPC + 20 % PIB; [2 %, 3 %) → same with a floor
of IPC + 0,5 pp; < 2 % → IPC. -/
def updateX5 (pib ipc : Rate) : Int :=
  if 3000 ≤ pib then 5 * ipc + pib
  else if 2000 ≤ pib then 5 * ipc + (if pib < 2500 then 2500 else pib)
  else 5 * ipc

/-- Source: DL 142/1999 [corpo] art. 6 n.º 5 (vigor 2016-04-14). "arredondada até à primeira casa
decimal": nearest 0,1 pp (100 milli-percent), half up. -/
def pensionUpdate (pib ipc : Rate) : Rate := ((updateX5 pib ipc + 250) / 500) * 100

theorem updateX5_ge_ipc (pib ipc : Rate) : 5 * ipc ≤ updateX5 pib ipc := by
  unfold updateX5; simp only [Rate] at *; split <;> (try split) <;> (try split) <;> omega

theorem updateX5_mono (p q ipc : Rate) (h : p ≤ q) : updateX5 p ipc ≤ updateX5 q ipc := by
  unfold updateX5; simp only [Rate] at *
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

theorem cliff_at_2pct (ipc : Rate) : updateX5 2000 ipc - updateX5 1999 ipc = 2500 := by
  unfold updateX5; simp; omega

theorem continuous_at_3pct (ipc : Rate) : updateX5 3000 ipc - updateX5 2999 ipc = 1 := by
  unfold updateX5; simp; omega

theorem floor_binds_iff (pib ipc : Rate) (h1 : 2000 ≤ pib) (h2 : pib < 3000) :
    updateX5 pib ipc = 5 * ipc + 2500 ↔ pib ≤ 2500 := by
  unfold updateX5; simp only [Rate] at *
  split <;> (try split) <;> (try split) <;> omega

example : pensionUpdate 2200 1500 = 2000 := by decide  -- PIB 2,2 %, IPC 1,5 % → 2,0 %
example : pensionUpdate 3200 1500 = 2100 := by decide  -- PIB 3,2 %: 1,5 + 0,64 → 2,1 %

/-! ## DL 142/1999 art. 10 and art. 12 -/

/-- Source: DL 142/1999 [corpo] art. 10 (vigor 1900-01-01). Insurers allocate "no mínimo, 75% dos
rendimentos financeiros que excedam a taxa técnica". -/
def allocationCompliant (financialIncome technicalReturn allocated : Cents) : Bool :=
  let excess := if technicalReturn < financialIncome then financialIncome - technicalReturn else 0
  decide (3 * excess ≤ 4 * allocated)

/-- Source: DL 142/1999 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Insurers granting increases equal or
above those of art. 6 are exempt that year from the art. 3 n.º 1 b) contribution. -/
def insurerExempt (granted required : Rate) : Bool := decide (required ≤ granted)

/-- Source: DL 142/1999 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Below art. 6, the FAT bears the
difference (the proportional reduction of the contribution is not quantified in the text). -/
def fatBearsDifference (granted required : Rate) : Rate :=
  if granted < required then required - granted else 0

theorem exempt_iff_no_difference (g r : Rate) :
    insurerExempt g r = true ↔ fatBearsDifference g r = 0 := by
  unfold insurerExempt fatBearsDifference; simp only [Rate] at *; split <;> simp <;> omega

/-! ## DL 164/1999 — Fundo de Garantia dos Alimentos Devidos a Menores -/

/-- Source: DL 164/1999 [corpo] art. 3 n.º 1, n.º 2 and n.º 6 (vigor 2012-12-21). Eligibility: debtor
fails to pay by the art. 189 means; minor's gross income and household per-capita income not above 1 IAS;
not institutionalised. -/
def fgadmEligible (debtorDefaults : Bool) (minorIncome perCapita ias : Cents)
    (institutionalised : Bool) : Bool :=
  debtorDefaults && decide (minorIncome ≤ ias) && decide (perCapita ≤ ias) && !institutionalised

/-- Source: DL 164/1999 [corpo] art. 3 n.º 5 (vigor 2012-12-21). Monthly benefit fixed by the court, at
most 1 IAS per debtor. -/
def fgadmAmountOk (perDebtor ias : Cents) : Bool := decide (0 ≤ perDebtor) && decide (perDebtor ≤ ias)

/-- Source: DL 164/1999 [corpo] art. 3 n.º 5 (vigor 2012-12-21). The cap is per debtor, so the total for
one minor is `nDebtors` IAS. -/
def fgadmTotalCap (nDebtors : Nat) (ias : Cents) : Cents := nDebtors * ias

/-- Source: DL 164/1999 [corpo] art. 5 n.º 2 and n.º 3 (vigor 2012-12-21). After 30 working days from
notification without reimbursement, IGFSS triggers coercive collection. -/
def fgadmCoerciveCollection (workingDaysSinceNotice : Nat) (reimbursed : Bool) : Bool :=
  !reimbursed && decide (30 < workingDaysSinceNotice)

/-- Source: DL 164/1999 [corpo] art. 9 n.º 4 and n.º 5 (vigor 2012-12-21). Without the annual proof, the
court gives 10 days; the benefit ceases if proof is still not made. -/
def fgadmCeases (annualProofMade proofAfterNotice : Bool) (daysSinceCourtNotice : Nat) : Bool :=
  !annualProofMade && !proofAfterNotice && decide (10 < daysSinceCourtNotice)

/-- Source: DL 164/1999 [corpo] art. 10 (vigor 2012-12-21). Unduly paid benefits: 30 days from
notification to restore; then IGFSS issues the debt certificate. -/
def fgadmDebtCertificate (daysSinceNotice : Nat) (restored : Bool) : Bool :=
  !restored && decide (30 < daysSinceNotice)

theorem fgadm_threshold_inclusive (ias : Cents) :
    fgadmEligible true ias ias ias false = true := by simp [fgadmEligible]

/-! ## DL 545/1999 — Tribunal Constitucional staff -/

/-- Source: DL 545/1999 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Three-year commission, renewed
automatically unless the President or the interested party gave notice "até 30 dias antes do seu
termo". -/
def commissionRenewed (termEnd : Date) (notice : Option Date) : Bool :=
  match notice with
  | none => true
  | some n => !(decide (n.toDays + 30 ≤ termEnd.toDays))

/-- Source: DL 545/1999 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Duration of the commission, in years. -/
def commissionYears : Nat := 3

/-- Source: DL 545/1999 [corpo] art. 15-A n.º 1 (vigor 2015-09-21). "até três assessores", each a doctor
or master in law or a personality of recognised merit. -/
def assessorsValid (qualified : List Bool) : Bool := decide (qualified.length ≤ 3) && qualified.all id

/-- Source: DL 545/1999 [corpo] art. 15-A n.º 2 and n.º 4 (vigor 2015-09-21). Pay at TRU level 46 unless
the assessor opts for the pay of the original post; no overtime pay. -/
def assessorPay (tru46 originPay : Cents) (optsOrigin : Bool) : Cents :=
  if optsOrigin then originPay else tru46

/-- Source: DL 545/1999 [corpo] art. 15-A n.º 3 (vigor 2015-09-21). Two-year commission renewable for
equal periods: end of the `k`-th period (k ≥ 1). -/
def assessorCommissionEnd (start : Date) (k : Nat) : Date := ⟨start.y + 2 * k, start.m, start.d⟩

inductive TcRole | general | courtOfficer | manager | cabinet | assessor15A
  deriving DecidableEq, Repr

/-- Source: DL 545/1999 [corpo] art. 26 n.º 1 and n.º 3 (vigor 2015-09-21). Monthly availability
supplement of 20 % of base pay (in 10⁻⁵ cent), except for court officers, managers, cabinet staff and
art. 15-A assessors. -/
def tcSupplement (role : TcRole) (base : Cents) : Int :=
  match role with
  | .general => scaled base 20000
  | _ => 0

/-- Source: DL 545/1999 [corpo] art. 26 n.º 2 (vigor 2015-09-21). The supplement counts for holiday and
Christmas subsidies (base for each subsidy, in 10⁻⁵ cent). -/
def tcSubsidyBase (role : TcRole) (base : Cents) : Int := base * 100000 + tcSupplement role base

theorem assessor_no_supplement (b : Cents) : tcSupplement .assessor15A b = 0 := rfl

theorem general_subsidy_120 (b : Cents) : tcSubsidyBase .general b = 120000 * b := by
  simp [tcSubsidyBase, tcSupplement, scaled]; omega

/-! ## DL 114/2001 -/

/-- Source: DL 114/2001 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Arbitral award: binding on the State
only when homologated (b)); definitive if the claimant does not appeal to the Minister within 30 days of
notification (c)). Commission of three arbitrators. -/
def awardDefinitive (homologated notified appealed : Bool) (daysSinceNotice : Nat) : Bool :=
  homologated && notified && !appealed && decide (30 < daysSinceNotice)

/-- Source: DL 114/2001 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Number of arbitrators. -/
def arbitrators : Nat := 3

inductive Dl114Violation | art13 | art14 | art16 | art12
  deriving DecidableEq, Repr

/-- Source: DL 114/2001 [corpo] art. 21 n.º 1 (vigor 1900-01-01). General coima frames in escudos. -/
def dl114Frame : Dl114Violation → Nat × Nat
  | .art13 => (500000, 9000000)
  | .art14 => (250000, 500000)
  | .art16 => (200000, 450000)
  | .art12 => (50000, 500000)

/-- Source: DL 114/2001 [corpo] art. 21 n.º 2 and n.º 3 (vigor 1900-01-01). Singular-person maximum
"750000$00", read as a cap on the general maximum; negligence punishable, maximum halved (RGCO art. 17
n.º 4). -/
def singularMaxCap (v : Dl114Violation) (singular negligent : Bool) : Nat :=
  let m := if singular then min (dl114Frame v).2 750000 else (dl114Frame v).2
  if negligent then negligentMax m else m

/-- Alternative (literal "replacement") reading of art. 21 n.º 2, for comparison only. -/
def singularMaxReplace (v : Dl114Violation) (singular : Bool) : Nat :=
  if singular then 750000 else (dl114Frame v).2

theorem dl114_readings_differ (v : Dl114Violation) :
    (v ≠ .art13 → (dl114Frame v).2 < singularMaxReplace v true ∧
        singularMaxCap v true false = (dl114Frame v).2) ∧
    singularMaxCap .art13 true false = 750000 := by
  cases v <;> decide

/-- Source: DL 114/2001 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Proceeds: 60 % State, 40 % the entity
that applied the coima (milli-percent). -/
def dl114Split : Rate × Rate := (60000, 40000)

theorem dl114_split_total : dl114Split.1 + dl114Split.2 = 100000 := by decide

/-! ## DL 214/2003 — honey -/

inductive HoneyKind | annexNamed | comb | chunkComb | industrial
  deriving DecidableEq, Repr

/-- Source: DL 214/2003 [decreto] art. 4 n.º 3 (vigor 2025-12-29). The sales names may be replaced by
plain "mel" except for comb honey, chunk honey and industrial honey. -/
def maySimplyCallMel : HoneyKind → Bool
  | .annexNamed => true
  | _ => false

/-- Source: DL 214/2003 [decreto] art. 4 n.º 5 and n.º 6 (vigor 2025-12-29). Industrial honey must bear
"Apenas para uso culinário"; and cannot carry the origin/quality complements of n.º 6. -/
def labelOk (k : HoneyKind) (culinaryMention originComplement : Bool) : Bool :=
  match k with
  | .industrial => culinaryMention && !originComplement
  | _ => true

/-- Source: DL 214/2003 [decreto] art. 4 n.º 11 (vigor 2025-12-29). More than four countries of origin and
the four largest shares (basis points, 10000 = 100 %) together above 50 %: may list only those four with
percentages. `rest` are the other countries' shares. -/
def mayListTopFour (a b c d : Nat) (rest : List Nat) : Bool :=
  !rest.isEmpty && decide (5000 < a + b + c + d)

/-- Source: DL 214/2003 [decreto] art. 4 n.º 12 (vigor 2025-12-29). Packs below 30 g net may use the
ISO 3166-1 alpha-2 codes. -/
def mayUseCountryCodes (netGrams : Nat) : Bool := decide (netGrams < 30)

/-- Source: DL 214/2003 [decreto] art. 4 n.º 8 (vigor 2025-12-29). Countries listed in decreasing order of
weight share. -/
def decreasingOrder : List Nat → Bool
  | x :: y :: t => decide (y ≤ x) && decreasingOrder (y :: t)
  | _ => true

theorem sum_le_len_mul (d : Nat) : ∀ l : List Nat, (∀ x ∈ l, x ≤ d) → l.foldr (· + ·) 0 ≤ l.length * d
  | [], _ => by simp
  | x :: t, h => by
    have hx := h x (by simp)
    have ih := sum_le_len_mul d t (fun y hy => h y (by simp [hy]))
    simp [List.foldr, Nat.succ_mul]
    omega

/-- With 5 to 7 countries of origin, ordered, shares summing to 100 %, the n.º 11 condition always holds. -/
theorem mel_abbrev_always_5to7 (a b c d : Nat) (rest : List Nat)
    (hord : d ≤ c ∧ c ≤ b ∧ b ≤ a) (hrest : ∀ x ∈ rest, x ≤ d)
    (hlen : 1 ≤ rest.length ∧ rest.length ≤ 3)
    (htot : a + b + c + d + rest.foldr (· + ·) 0 = 10000) :
    mayListTopFour a b c d rest = true := by
  have hs := sum_le_len_mul d rest hrest
  have hne : rest.isEmpty = false := by
    cases rest with
    | nil => simp at hlen
    | cons _ _ => rfl
  have hm : rest.length * d ≤ 3 * d := Nat.mul_le_mul_right d hlen.2
  simp [mayListTopFour, hne]
  omega

theorem mel_abbrev_fails_8_equal :
    mayListTopFour 1250 1250 1250 1250 [1250, 1250, 1250, 1250] = false := by decide

/-- Accessory sanctions a)–f) of DL 214/2003 art. 8 n.º 1. -/
inductive AccessorySanction | lossOfObjects | professionBan | subsidyLoss | fairBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 214/2003 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duration limit of two years for
sanctions b) to f). -/
def accessoryDurationOk : AccessorySanction → Nat → Bool
  | .lossOfObjects, _ => true
  | _, months => decide (months ≤ 24)

/-! ## DL 167/2004 art. 3 -/

/-- Source: DL 167/2004 [decreto] art. 3 c) (vigor 2010-05-29). "proteína = azoto total (Kjeldahl) x
6,25", in hundredths of the nitrogen unit. -/
def proteinX100 (nitrogen : Nat) : Nat := nitrogen * 625

/-- Source: DL 167/2004 [decreto] art. 3 l) (vigor 2010-05-29). "Quantidade significativa": 15 % of the
recommended daily allowance per 100 g / 100 ml / single-portion pack (read as at least 15 %). -/
def significantAmount (amount rda : Nat) : Bool := decide (15 * rda ≤ 100 * amount)

end Law.Acts.Varios.P1888
