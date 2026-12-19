import Law.Prazos.Counting

/-!
# Portaria 14/2015 (procedures for UPP / UPAC under DL 153/2014): arts. 2, 4, 5, 7, 8, 9, 12, 13, 14, 17,
# 18, 19, 20

## Articles formalized
* art. 2: scope; n.º 3 exemption of UPAC ≤ 200 W from prior control (`exempt`, `appliesTo`).
* art. 4: which title each unit needs — UPP registo (n.º 1, `uppNeedsRegisto`), UPAC alíneas a), b), c) of
  n.º 2 (`art4a`, `art4b`, `art4c`).
* art. 5: UPP injection-power cap and renewable source (n.º 2 b) i), iii), `uppFieldsOk`); third-party promoter
  needs a written contract (n.º 2 a) iv)); discount / category editable until the fee is paid (n.ºs 5–6,
  `discountEditable`).
* art. 7: payment of the registration fee in 10 business days, caducidade, rescue by double payment in the next
  10 business days, extended to the other art. 19 fees (`payDeadline`, `graceDeadline`, `payOutcome`, `amountDue`).
* art. 8 and 13: registo procedure for UPP and UPAC — who is consulted (13 n.º 1, `ordConsulted`,
  `retailerConsulted`), 10-business-day deadlines, rejection grounds, conditional acceptance with 22 (UPP) / 30
  (UPAC) business days to correct, the UPAC waiver of injection (13 n.º 8) (`art8Outcome`, `art13Outcome`,
  `stepEnd`), monthly lists by day 10 (13 n.º 14, 14 n.º 8, `monthlyListDeadline`).
* art. 9: allocation of connection power by highest discount, ties by acceptance order, up to the quota
  (`ranksBefore`, `rank`, `allocate`); carry-over, 10-business-day window to change the discount, compulsory
  change/confirmation and archiving (n.ºs 4–8, `mustAlterOrConfirm`, `archived`).
* art. 12: when a UPAC must register (n.º 1, `art12Registo`); the installed ≤ 2 × injection cap and identity of
  holder (n.º 3, `upacCapA`, `upacCapB`, `upacHolderOk`).
* art. 14: mera comunicação prévia (n.ºs 1–2, `art14Mcp`); operation may start upon completion (n.º 7).
* art. 17: Category II / III equipment and the fallback to Category I (`catIIEquip`, `catIIIEquip`,
  `certCategory`, `fallbackTariff`).
* art. 18: when the CUR is notified (n.º 1, `curNotified`); quarterly list by day 10 (n.º 3, `curListDeadline`).
* art. 19: fee table (n.º 1 a)–b), `regFees`), percentage fees (c)–f), `derivedFee`), when they are paid (n.º 2).
* art. 20: transitional rules for micro/miniprodução — defaults after 12 business days (`transCategory`,
  `transDiscount`), lapse of old general-regime requests (`oldRequestSurvives`).

## Modelling choices and readings
* Powers in watts (`Nat`): 200 W, 1,5 kW = 1500, 1 MW = 1 000 000. Fees in `Cents`.
* "Dias úteis" are counted by the CPA regime (`Law.Prazos.cpaEnd C false`), parametric in the calendar `C`:
  these are administrative procedures before the DGEG/SERUP.
* Fee bands "de X a Y" overlap at their end points as written; we read each band as (X, Y] (the first band
  "até 1,5 kW" as [0, 1,5 kW]). This is a drafting slip that changes nothing beyond the boundary points.
* Art. 9 n.º 1 "que couberem na quota": read as the ranked prefix that fits (allocation stops at the first
  registration that does not fit; it transits to the next session, n.º 4). Skipping it to fit smaller ones is
  the other reading; `allocate_le_quota` holds for both.
* Art. 8 n.º 7 / 13 n.º 7 list rejection grounds "nomeadamente": other grounds are a `Bool` input
  (`otherGround`). Failure to correct within the deadline after a conditional acceptance is read as rejection.
* Art. 12 n.º 1 is read as the full list of conditions for registo (a) is cumulative with b) / c) / d)).
* A UPAC whose installation is not connected to the RESP cannot inject; theorems assume this where needed.

## Findings
1. Off-grid renewable UPAC trading guarantees of origin (`offgrid_go_conflict`). Art. 4 n.º 2 a) requires
  «registo prévio e de certificado de exploração» for «a UPAC com instalação de utilização sem ligação à RESP
  ... [que] utiliza fontes de energia renovável, e pretenda transacionar garantias», but art. 14 n.º 2 puts every
  off-grid UPAC under mera comunicação prévia «independentemente da respetiva potência instalada», and art. 12
  n.º 1 a) admits registo only when the MCP requirements of art. 14 n.ºs 1–2 are not met. So the portaria routes
  that unit to MCP (no DGEG validation, art. 14 n.º 7), contradicting its own art. 4 n.º 2 a) (and DL 153/2014
  art. 4 n.º 9, read from the DB). Depends on reading art. 12 n.º 1 as exhaustive.
2. Fee table (`literal_overlap`, `literal_overlap_all`). Art. 19 n.º 1 a) iv) «de 100 kW a 250 MW - (euro) 500»
  and v) «de 250 kW a 1 MW - (euro) 750» (same in b) iii)/iv): €300/€500): read literally, every unit in
  (250 kW, 1 MW] falls in two bands with different fees. With "250 kW" (`corrected`) the table is a partition
  (`corrected_withInj_unique`).
3. No fee for a small non-injecting registo (`small_noinj_registo_no_fee`). A connected renewable UPAC ≤ 1,5 kW
  that does not inject but trades guarantees of origin must register (art. 12 n.º 1 c)), but art. 19 n.º 1 b)
  (UPAC «sem injeção de potência na rede») starts at 1,5 kW: no registration fee is fixed for it.

## Notes (not findings)
* `connected_partition`: for a UPAC connected to the RESP, exactly one of exemption (art. 2 n.º 3), MCP (14),
  registo (12) or licences (4 n.º 2 c)) applies. `art4_ab_overlap`: art. 4 n.º 2 a) and b) both cover a
  200 W–1,5 kW UPAC that injects; art. 14 n.º 1 a) resolves it (no MCP when injecting).
* Off-grid overlaps that mirror DL 153/2014 art. 4 n.ºs 3, 6, 7 (read from the DB): an off-grid UPAC > 1 MW is
  under both art. 4 n.º 2 b) (MCP) and c) (licences) (`offgrid_large_overlap`); an off-grid UPAC ≤ 200 W is
  exempt (art. 2 n.º 3) and under MCP (art. 14 n.º 2) (`offgrid_tiny_overlap`). Resolution by speciality is
  arguable either way; recorded, not claimed.
* Art. 12 n.º 3 b) ii): the cap «não pode ser superior a duas vezes a potência indicada na subalínea anterior»
  has no reference value when no injection is indicated. Read as injection power 0 (`upacCapB`) it would bar
  every non-injecting UPAC (`capB_bars_noninjecting`); we take reading A (cap only when injecting).
* Art. 12 n.º 1 d) is subsumed by c) except that d) does not require a renewable source for GO trading
  (guarantees of origin presuppose renewables): harmless. Art. 4 n.º 2 a) says «garantias de energia» for
  «garantias de origem». Art. 19 n.º 1 e)/f) cover only alterations without certificate for UP without injection
  and with certificate for UP with injection; the other two combinations have no fee (`derivedFee` = none).
* UPP correction period 22 business days (art. 8 n.º 10) vs UPAC 30 (art. 13 n.º 11); UPP technical failure
  rejects (8 n.º 7 b)) while for UPAC it only blocks injection if waived (13 n.º 8) (`art13_waiver_never_rejects`).
* Context read from the DB: DL 153/2014 is marked revoked (DL 162/2019 decreto art. 31, «sem prejuízo do
  disposto nos n.os 1 e 3 do artigo 29.º»); the portaria itself is not marked revoked. Art. 20 is transitional
  (spent in practice); formalized for completeness.

## Left out
Lists of mandatory form fields (beyond the decidable constraints), the AR substitution of ORD/CUR (8 n.º 13),
instructions and electronic platform; art. 18 n.º 2 (subsidiary application of DL 153/2014 art. 34) and n.º 4
(list contents); art. 19 n.º 3 (regional revenue, protocol).
-/

namespace Law.Acts.Portaria_14_2015.P007
open Law Law.Prazos

/-! ## Units and titles -/

/-- A self-consumption unit (UPAC). Power in watts. -/
structure Upac where
  installed : Nat
  /-- intends to supply to the RESP the energy produced and not consumed (art. 24 DL 153/2014) -/
  injects : Bool
  /-- utilisation installation connected to the RESP -/
  connected : Bool
  renewable : Bool
  tradesGO : Bool
deriving DecidableEq, Repr

def oneMW : Nat := 1000000

/-- Source: Portaria 14/2015 [corpo] art. 2 n.º 3 (vigor 1900-01-01). A UPAC ≤ 200 W is exempt from prior
control if it does not supply the RESP and its holder does not trade guarantees of origin. -/
def exempt (u : Upac) : Bool := decide (u.installed ≤ 200) && !u.injects && !u.tradesGO

/-- Source: Portaria 14/2015 [corpo] art. 2 n.ºs 1-3 (vigor 1900-01-01). The portaria applies to UPP
(subject to registo and certificate) and to UPAC subject to some prior control, i.e. not exempt. -/
def appliesTo (isUPP : Bool) (u : Upac) : Bool := isUPP || !exempt u

/-- Source: Portaria 14/2015 [corpo] art. 4 n.º 1 (vigor 1900-01-01). A UPP using renewables and selling all
its energy to the RESP files a registo prévio. -/
def uppNeedsRegisto (renewable sellsAll : Bool) : Bool := renewable && sellsAll

/-- Source: Portaria 14/2015 [corpo] art. 4 n.º 2 a) (vigor 1900-01-01). Registo prévio + certificado. -/
def art4a (u : Upac) : Bool :=
  decide (1500 < u.installed ∧ u.installed ≤ oneMW) || (decide (u.installed ≤ 1500) && u.injects) ||
  (!u.connected && u.renewable && u.tradesGO)

/-- Source: Portaria 14/2015 [corpo] art. 4 n.º 2 b) (vigor 1900-01-01). Mera comunicação prévia. -/
def art4b (u : Upac) : Bool := decide (200 < u.installed ∧ u.installed ≤ 1500) || !u.connected

/-- Source: Portaria 14/2015 [corpo] art. 4 n.º 2 c) (vigor 1900-01-01). Production and operation licences. -/
def art4c (u : Upac) : Bool := decide (oneMW < u.installed)

/-- Source: Portaria 14/2015 [corpo] art. 14 n.ºs 1-2 (vigor 1900-01-01). MCP: (no supply to the RESP,
200 W < P ≤ 1,5 kW, no GO trading if renewable) or utilisation installation not connected to the RESP. -/
def art14Mcp (u : Upac) : Bool :=
  (!u.injects && decide (200 < u.installed ∧ u.installed ≤ 1500) && !(u.renewable && u.tradesGO)) ||
  !u.connected

/-- Source: Portaria 14/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Registo of a UPAC: not under MCP (a)
and (1,5 kW < P ≤ 1 MW (b), or P ≤ 1,5 kW supplying the RESP or trading GO if renewable (c), or P ≤ 200 W
supplying the RESP or trading GO (d)). -/
def art12Registo (u : Upac) : Bool :=
  !art14Mcp u &&
  (decide (1500 < u.installed ∧ u.installed ≤ oneMW) ||
   (decide (u.installed ≤ 1500) && (u.injects || (u.renewable && u.tradesGO))) ||
   (decide (u.installed ≤ 200) && (u.injects || u.tradesGO)))

/-- Source: Portaria 14/2015 [corpo] art. 14 n.º 7 (vigor 1900-01-01). Under MCP, operation may start as soon
as the communication is complete, without DGEG validation. -/
def mayStartUnderMcp (u : Upac) (communicationComplete : Bool) : Bool := art14Mcp u && communicationComplete

/-- Connected UPAC: exactly one regime applies. -/
theorem connected_partition (u : Upac) (hc : u.connected = true) :
    [exempt u, art14Mcp u, art12Registo u, art4c u].count true = 1 := by
  obtain ⟨p, i, c, r, g⟩ := u
  simp only at hc; subst hc
  simp only [exempt, art14Mcp, art12Registo, art4c, oneMW]
  rcases Nat.lt_or_ge 200 p with h1 | h1 <;> rcases Nat.lt_or_ge 1500 p with h2 | h2 <;>
    rcases Nat.lt_or_ge 1000000 p with h3 | h3 <;>
    cases i <;> cases r <;> cases g <;>
    simp [h1, h2, h3, Nat.not_le.mpr, Nat.not_lt.mpr] <;> omega

/-- Art. 4 n.º 2 a) and b) overlap for an injecting UPAC in (200 W, 1,5 kW]; art. 14 resolves it. -/
theorem art4_ab_overlap :
    let u : Upac := ⟨1000, true, true, true, false⟩
    art4a u = true ∧ art4b u = true ∧ art14Mcp u = false ∧ art12Registo u = true := by decide

/-- FINDING 1: an off-grid renewable UPAC trading GO needs registo under art. 4 n.º 2 a), but arts. 12 and 14
route it to MCP and exclude registo. -/
theorem offgrid_go_conflict (u : Upac) (hc : u.connected = false) (hr : u.renewable = true)
    (hg : u.tradesGO = true) :
    art4a u = true ∧ art12Registo u = false ∧ art14Mcp u = true := by
  simp [art4a, art12Registo, art14Mcp, hc, hr, hg]

/-- Note: an off-grid UPAC above 1 MW is under both art. 4 n.º 2 b) and c). -/
theorem offgrid_large_overlap (u : Upac) (hc : u.connected = false) (hp : oneMW < u.installed) :
    art4b u = true ∧ art4c u = true := by
  simp [art4b, art4c, hc, hp]

/-- Note: an off-grid UPAC ≤ 200 W not trading GO is both exempt (art. 2 n.º 3) and under MCP (art. 14 n.º 2). -/
theorem offgrid_tiny_overlap (u : Upac) (hc : u.connected = false) (hi : u.injects = false)
    (hg : u.tradesGO = false) (hp : u.installed ≤ 200) :
    exempt u = true ∧ art14Mcp u = true := by
  simp [exempt, art14Mcp, hc, hi, hg, hp]

/-! ## Art. 5 and art. 12 n.º 3 — decidable field constraints -/

/-- Source: Portaria 14/2015 [corpo] art. 5 n.º 2 a) iv), b) i), iii) (vigor 1900-01-01). UPP: injection power
≤ 250 kW and ≤ 100 % of the contracted power; renewable source; a third-party promoter must declare a written
contract with the holder of the utilisation installation (and attach a certified copy). -/
def uppFieldsOk (injection contracted : Nat) (renewable thirdParty writtenContract : Bool) : Bool :=
  decide (injection ≤ 250000 ∧ injection ≤ contracted) && renewable && (!thirdParty || writtenContract)

/-- Source: Portaria 14/2015 [corpo] art. 5 n.ºs 5-6 (vigor 1900-01-01). The discount offered (and the category)
may be changed until the registration fee is paid (art. 7 n.ºs 2-3); afterwards only under art. 9 n.ºs 5-7. -/
def discountEditable (feePaid : Bool) : Bool := !feePaid

/-- Source: Portaria 14/2015 [corpo] art. 12 n.º 3 b) i)-ii) (vigor 1900-01-01). Installed power ≤ 2 × the
injection power indicated. Reading A: the cap applies only when an injection power is indicated. -/
def upacCapA (installed : Nat) (injection : Option Nat) : Bool :=
  match injection with
  | none => true
  | some i => decide (installed ≤ 2 * i)

/-- Reading B of art. 12 n.º 3 b) ii): no injection = injection power 0. -/
def upacCapB (installed : Nat) (injection : Option Nat) : Bool := decide (installed ≤ 2 * injection.getD 0)

theorem capB_bars_noninjecting (p : Nat) (hp : 0 < p) : upacCapB p none = false ∧ upacCapA p none = true := by
  simp [upacCapB, upacCapA]; omega

/-- Source: Portaria 14/2015 [corpo] art. 12 n.º 3 c) i), iii) (vigor 1900-01-01). The holder of the utilisation
installation and of the supply contract (if any) must be the promoter. -/
def upacHolderOk (promoter installHolder : Nat) (contractHolder : Option Nat) : Bool :=
  promoter == installHolder && (contractHolder.map (· == promoter)).getD true

/-! ## Art. 7 — payment of the registration fee -/

/-- Source: Portaria 14/2015 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Pay within 10 business days of the
receipt of the inscription (day numbers, CPA counting). -/
def payDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false receipt 10

/-- Source: Portaria 14/2015 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Caducidade avoided by paying double in the
10 business days after the end of the n.º 2 period. -/
def graceDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false (payDeadline C receipt) 10

inductive PayOutcome | onTime | doubled | lapsed
deriving DecidableEq, Repr

/-- Source: Portaria 14/2015 [corpo] art. 7 n.ºs 2-4 (vigor 1900-01-01). Outcome of a payment on day `pay`;
n.º 4 applies the same rule to the other fees of art. 19. -/
def payOutcome (C : Cal) (receipt pay : Nat) : PayOutcome :=
  if pay ≤ payDeadline C receipt then .onTime
  else if pay ≤ graceDeadline C receipt then .doubled
  else .lapsed

/-- Source: Portaria 14/2015 [corpo] art. 7 n.ºs 2-3 (vigor 1900-01-01). Amount due (none: lapsed). -/
def amountDue (C : Cal) (receipt pay : Nat) (fee : Cents) : Option Cents :=
  match payOutcome C receipt pay with
  | .onTime => some fee
  | .doubled => some (2 * fee)
  | .lapsed => none

/-- Every business-day period of `n` days ends at least `n` calendar days after its start. -/
theorem cpaEnd_ge (C : Cal) (s n : Nat) : s + n ≤ cpaEnd C false s n := by
  unfold cpaEnd
  simp only [Bool.false_eq_true, ite_false]
  have h1 := addC_ge C.biz s n
  have h2 := roll_ge C.opn (addC C.biz s n)
  omega

/-- The rescue window is at least 10 calendar days long and starts after the first period, for every calendar. -/
theorem grace_after (C : Cal) (r : Nat) : payDeadline C r + 10 ≤ graceDeadline C r :=
  cpaEnd_ge C _ 10

theorem first_period_ge (C : Cal) (r : Nat) : r + 10 ≤ payDeadline C r := cpaEnd_ge C r 10

/-! ## Arts. 8 and 13 — registo procedure -/

/-- Source: Portaria 14/2015 [corpo] art. 8 n.ºs 4, 6, 8, 10, 11 (vigor 1900-01-01). Business-day steps for a
UPP: opinions 10, validation 10, hearing 10, correction 22, final notice 10. -/
def art8Days : List Nat := [10, 10, 10, 22, 10]

/-- Source: Portaria 14/2015 [corpo] art. 13 n.ºs 4, 6, 9, 11, 12 (vigor 1900-01-01). Same steps for a UPAC,
with 30 business days to correct. -/
def art13Days : List Nat := [10, 10, 10, 30, 10]

/-- End of a step of `n` business days started on day `s`. -/
def stepEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- Source: Portaria 14/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The ORD is consulted only if injection
is intended; the retailer only if the utilisation installation is connected to the RESP. -/
def ordConsulted (u : Upac) : Bool := u.injects
def retailerConsulted (u : Upac) : Bool := u.connected

inductive Notice | accepted | rejected | conditional
deriving DecidableEq, Repr

/-- Source: Portaria 14/2015 [corpo] art. 8 n.ºs 6, 7, 10, 12 (vigor 1900-01-01). UPP: rejection if the legal
requirements fail, if the ORD finds no technical conditions affecting grid safety, or another ground
("nomeadamente"); otherwise conditional acceptance when there are deficiencies, accepted if corrected within 22
business days. `correctedOn` is the day of correction (if any), `notice` the day of the conditional notice. -/
def art8Outcome (C : Cal) (legalOk technicalOk otherGround deficiencies : Bool) (notice : Nat)
    (correctedOn : Option Nat) : Notice :=
  if !legalOk || !technicalOk || otherGround then .rejected
  else if !deficiencies then .accepted
  else match correctedOn with
    | some d => if d ≤ stepEnd C notice 22 then .accepted else .rejected
    | none => .rejected

/-- Source: Portaria 14/2015 [corpo] art. 13 n.ºs 6, 7, 8, 11, 13 (vigor 1900-01-01). UPAC: as art. 8 but 30
business days to correct, and a technical objection of the ORD does not reject if the promoter waives
injection (the unit is then registered without injection). Result: notice and whether injection is kept. -/
def art13Outcome (C : Cal) (legalOk technicalOk waivesInjection otherGround deficiencies : Bool) (notice : Nat)
    (correctedOn : Option Nat) : Notice × Bool :=
  if !legalOk || otherGround || (!technicalOk && !waivesInjection) then (.rejected, false)
  else
    let inj := technicalOk
    if !deficiencies then (.accepted, inj)
    else match correctedOn with
      | some d => if d ≤ stepEnd C notice 30 then (.accepted, inj) else (.rejected, false)
      | none => (.rejected, false)

theorem art8_technical_rejects (C : Cal) (o d : Bool) (n : Nat) (c : Option Nat) :
    art8Outcome C true false o d n c = .rejected := by simp [art8Outcome]

theorem art13_waiver_never_rejects (C : Cal) (n : Nat) :
    art13Outcome C true false true false false n none = (.accepted, false) := by simp [art13Outcome]

/-- A correction after the 22nd and by the 30th business day after the conditional notice saves a UPAC
registo but not a UPP one, for every calendar. -/
theorem correction_gap (C : Cal) (n d : Nat) (h1 : stepEnd C n 22 < d) (h2 : d ≤ stepEnd C n 30) :
    art8Outcome C true true false true n (some d) = .rejected ∧
    art13Outcome C true true false false true n (some d) = (.accepted, true) := by
  constructor
  · simp [art8Outcome]; omega
  · simp [art13Outcome]; omega

/-- Source: Portaria 14/2015 [corpo] art. 13 n.º 14 (vigor 1900-01-01) and art. 14 n.º 8 (vigor 1900-01-01).
Monthly list of registos / communications of month `m` of year `y`, published by day 10 of the next month. -/
def monthlyListDeadline (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩

/-! ## Art. 9 — allocation of connection power -/

structure Reg where
  id : Nat
  power : Nat
  /-- offered discount on the reference tariff (any fixed unit of €/kWh) -/
  discount : Nat
  /-- precedence of acceptance of the registo -/
  order : Nat
deriving DecidableEq, Repr

/-- Source: Portaria 14/2015 [corpo] art. 9 n.ºs 1-3 (vigor 2015-03-03). Ranking within a category: higher
discount first; on a tie, earlier acceptance first. -/
def ranksBefore (a b : Reg) : Bool := a.discount > b.discount || (a.discount == b.discount && a.order < b.order)

def insertR (r : Reg) : List Reg → List Reg
  | [] => [r]
  | x :: xs => if ranksBefore r x then r :: x :: xs else x :: insertR r xs

def rank : List Reg → List Reg
  | [] => []
  | r :: rs => insertR r (rank rs)

/-- Source: Portaria 14/2015 [corpo] art. 9 n.ºs 1-2, 4 (vigor 2015-03-03). Registrations obtaining connection
power in a session with quota `q` (watts), from a ranked list: the prefix that fits; the rest transit to the
next session. -/
def allocate (q : Nat) : List Reg → List Reg
  | [] => []
  | r :: rs => if r.power ≤ q then r :: allocate (q - r.power) rs else []

def totalPower (l : List Reg) : Nat := (l.map (·.power)).foldr (· + ·) 0

theorem allocate_le_quota (q : Nat) (l : List Reg) : totalPower (allocate q l) ≤ q := by
  induction l generalizing q with
  | nil => simp [allocate, totalPower]
  | cons r rs ih =>
    unfold allocate
    split
    · have := ih (q - r.power)
      simp only [totalPower, List.map_cons, List.foldr_cons] at *
      omega
    · simp [totalPower]

/-- Session allocation for one category (art. 9 n.º 1: categories I, II, III each with its quota). -/
def session (q : Nat) (regs : List Reg) : List Reg := allocate q (rank regs)

/-- Source: Portaria 14/2015 [corpo] art. 9 n.º 5 (vigor 2015-03-03). Window to change the discount after a
session in which the registo got no power: 10 business days after the close of the session. -/
def alterWindowEnd (C : Cal) (close : Nat) : Nat := cpaEnd C false close 10

/-- Source: Portaria 14/2015 [corpo] art. 9 n.º 6 (vigor 2015-03-03). Change or confirmation of the discount is
compulsory after three consecutive sessions with an unchanged discount and no power (a), or for a session in
the following year, within 10 business days after the end of the year (b). -/
def mustAlterOrConfirm (unchangedSessionsWithoutPower : Nat) (nextYearSession : Bool) : Bool :=
  decide (3 ≤ unchangedSessionsWithoutPower) || nextYearSession

def yearEndWindowEnd (C : Cal) (dec31 : Nat) : Nat := cpaEnd C false dec31 10

/-- Source: Portaria 14/2015 [corpo] art. 9 n.ºs 7-8 (vigor 2015-03-03). Failing a compulsory change /
confirmation archives the registo; it can only be resumed by a new registo procedure. -/
def archived (unchangedSessionsWithoutPower : Nat) (nextYearSession alteredOrConfirmed : Bool) : Bool :=
  mustAlterOrConfirm unchangedSessionsWithoutPower nextYearSession && !alteredOrConfirmed

/-! ## Art. 17 — inspection, Categories II and III -/

inductive Cat | I | II | III
deriving DecidableEq, Repr

/-- Source: Portaria 14/2015 [corpo] art. 17 n.º 2 a) (vigor 2015-03-03). Category II: charging point
installed at the consumption site, or the producer owns/leases an electric car or motorcycle. -/
def catIIEquip (chargingPoint ownsOrLeasesEV : Bool) : Bool := chargingPoint || ownsOrLeasesEV

/-- Source: Portaria 14/2015 [corpo] art. 17 n.º 2 b) (vigor 2015-03-03). Category III: solar thermal
collectors with ≥ 2 m² (= 200 dm²) useful area for water heating, or a biomass boiler with equivalent annual
thermal production (judgement: `biomassEquivalent`). -/
def catIIIEquip (collectorArea_dm2 : Nat) (biomassEquivalent : Bool) : Bool :=
  decide (200 ≤ collectorArea_dm2) || biomassEquivalent

/-- Source: Portaria 14/2015 [corpo] art. 17 n.º 4 (vigor 2015-03-03). If inspection or reinspection does not
prove the equipment of the chosen category, the certificate is issued for Category I. -/
def certCategory (chosen : Cat) (equipmentProven : Bool) : Cat :=
  match chosen with
  | .I => .I
  | c => if equipmentProven then c else .I

/-- Source: Portaria 14/2015 [corpo] art. 17 n.º 4 (vigor 2015-03-03). Tariff on fallback: the one set in the
last power-allocation session held at the date of the inspection request. `sessions`: (day, tariff) in
chronological order. -/
def fallbackTariff (sessions : List (Nat × Cents)) (requestDay : Nat) : Option Cents :=
  ((sessions.filter (fun s => s.1 ≤ requestDay)).getLast?).map (·.2)

theorem certCategory_proven (c : Cat) : certCategory c true = c := by cases c <;> rfl

/-! ## Art. 18 — CUR -/

/-- Source: Portaria 14/2015 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The SERUP notifies the CUR of the
certificate for a UPP, or for a renewable UPAC ≤ 1 MW connected to the RESP whose holder opted, in the
inspection request, to sell the surplus to the CUR. -/
def curNotified (isUPP : Bool) (u : Upac) (optedSellToCUR : Bool) : Bool :=
  isUPP || (u.renewable && decide (u.installed ≤ oneMW) && u.connected && optedSellToCUR)

/-- Source: Portaria 14/2015 [corpo] art. 18 n.º 3 (vigor 1900-01-01). The CUR's list of contracts for quarter
`q` (1-4) of year `y` is due by day 10 of the month after the quarter. -/
def curListDeadline (y q : Nat) : Date := if q ≥ 4 then ⟨y + 1, 1, 10⟩ else ⟨y, 3 * q + 1, 10⟩

/-! ## Art. 19 — fees -/

inductive Reading | literal | corrected
deriving DecidableEq, Repr

/-- Upper end of band a) iv) / b) iii): "250 MW" as written, or 250 kW. -/
def bandTop : Reading → Nat
  | .literal => 250000000
  | .corrected => 250000

/-- Source: Portaria 14/2015 [corpo] art. 19 n.º 1 a)-b) (vigor 1900-01-01). All registration fees (cents)
whose band contains installed power `p` (W): a) UPP and UPAC with injection €30 / 100 / 250 / 500 / 750;
b) UPAC without injection €70 / 175 / 300 / 500. Bands read as (lower, upper]. -/
def regFees (r : Reading) (withInj : Bool) (p : Nat) : List Cents :=
  let inB (lo hi : Nat) := decide (lo < p ∧ p ≤ hi)
  if withInj then
    (if p ≤ 1500 then [3000] else []) ++ (if inB 1500 5000 then [10000] else []) ++
    (if inB 5000 100000 then [25000] else []) ++ (if inB 100000 (bandTop r) then [50000] else []) ++
    (if inB 250000 oneMW then [75000] else [])
  else
    (if inB 1500 5000 then [7000] else []) ++ (if inB 5000 100000 then [17500] else []) ++
    (if inB 100000 (bandTop r) then [30000] else []) ++ (if inB 250000 oneMW then [50000] else [])

/-- FINDING 2: as written, a 500 kW unit falls in two bands. -/
theorem literal_overlap :
    regFees .literal true 500000 = [50000, 75000] ∧ regFees .literal false 500000 = [30000, 50000] := by decide

theorem literal_overlap_all (p : Nat) (h1 : 250000 < p) (h2 : p ≤ oneMW) :
    (regFees .literal true p).length = 2 ∧ (regFees .literal false p).length = 2 := by
  simp only [regFees, bandTop, oneMW] at *
  constructor <;> (repeat' split) <;> simp_all <;> omega

/-- With "250 kW" the table with injection is a partition of [0, 1 MW]. -/
theorem corrected_withInj_unique (p : Nat) (h : p ≤ oneMW) : (regFees .corrected true p).length = 1 := by
  simp only [regFees, bandTop, oneMW] at *
  (repeat' split) <;> simp_all <;> omega

/-- FINDING 3: a connected renewable UPAC ≤ 1,5 kW that does not inject but trades GO must register, and no
fee band covers it. -/
theorem small_noinj_registo_no_fee (r : Reading) (u : Upac) (hc : u.connected = true) (hi : u.injects = false)
    (hr : u.renewable = true) (hg : u.tradesGO = true) (hp : u.installed ≤ 1500) :
    art12Registo u = true ∧ regFees r false u.installed = [] := by
  obtain ⟨p, i, c, rr, g⟩ := u
  simp only at hc hi hr hg hp; subst hc hi hr hg
  constructor
  · simp [art12Registo, art14Mcp, hp]
  · cases r <;> simp [regFees, bandTop, oneMW] <;> omega

inductive OtherFee
  | reinspection | periodicInspection | alterNoCertNoInj | alterCertInj
deriving DecidableEq, Repr

/-- Source: Portaria 14/2015 [corpo] art. 19 n.º 1 c)-f) (vigor 1900-01-01). Fees as a percentage of the
applicable registration fee: reinspection 30 %, periodic inspection 20 %, alteration not needing a certificate
of a UP without injection 20 %, alteration needing a certificate of a UP with injection 40 %. Other
alteration cases: no fee fixed (none). -/
def derivedFee (f : OtherFee) (reg : Cents) : Cents :=
  match f with
  | .reinspection => reg * 30 / 100
  | .periodicInspection => reg * 20 / 100
  | .alterNoCertNoInj => reg * 20 / 100
  | .alterCertInj => reg * 40 / 100

/-- Source: Portaria 14/2015 [corpo] art. 19 n.º 1 e)-f) (vigor 1900-01-01). Alteration fee for a UP
(with/without injection) whose alteration does/does not need an operation certificate. -/
def alterationFee (withInj needsCert : Bool) (reg : Cents) : Option Cents :=
  match withInj, needsCert with
  | false, false => some (derivedFee .alterNoCertNoInj reg)
  | true, true => some (derivedFee .alterCertInj reg)
  | _, _ => none

/-- Source: Portaria 14/2015 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Fees c), e), f) are paid with the
request; d) is assessed right after the inspection. `true` = due at the request. -/
def dueAtRequest (f : OtherFee) : Bool :=
  match f with
  | .periodicInspection => false
  | _ => true

/-! ## Art. 20 — transitional rules -/

/-- Source: Portaria 14/2015 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Promoters communicate within 12
business days of the entry into force of the portaria (`entry`). -/
def transDeadline (C : Cal) (entry : Nat) : Nat := cpaEnd C false entry 12

/-- Source: Portaria 14/2015 [corpo] art. 20 n.º 2 a) (vigor 1900-01-01). Category chosen in time, otherwise
Category I (for promoters in escalões I, II, III of micro/miniprodução). -/
def transCategory (C : Cal) (entry : Nat) (choice : Option (Cat × Nat)) : Cat :=
  match choice with
  | some (c, d) => if d ≤ transDeadline C entry then c else .I
  | none => .I

/-- Source: Portaria 14/2015 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). Discount communicated in time,
otherwise the previously offered one is kept. -/
def transDiscount (C : Cal) (entry : Nat) (previous : Nat) (choice : Option (Nat × Nat)) : Nat :=
  match choice with
  | some (v, d) => if d ≤ transDeadline C entry then v else previous
  | none => previous

/-- Source: Portaria 14/2015 [corpo] art. 20 n.º 3 (vigor 1900-01-01). A general-regime request without power
allocated survives only if a new request is filed within 12 business days of the start of operation of the
platform (art. 22); otherwise it lapses and the fees are refunded on request. -/
def oldRequestSurvives (C : Cal) (platformStart : Nat) (newRequestOn : Option Nat) : Bool :=
  match newRequestOn with
  | some d => decide (d ≤ cpaEnd C false platformStart 12)
  | none => false

def refundDue (C : Cal) (platformStart : Nat) (newRequestOn : Option Nat) (requested : Bool) : Bool :=
  !oldRequestSurvives C platformStart newRequestOn && requested

/-- Source: Portaria 14/2015 [corpo] art. 20 n.ºs 1, 4 (vigor 1900-01-01). Regime governing a micro/mini
registo pending at the entry into force of DL 153/2014: without power allocated (bonified regime) → this
portaria; with power allocated but no certificate → DL 153/2014 (with art. 45 n.º 1 a)/b) once certified). -/
inductive TransRegime | thisPortaria | dl153Directly
deriving DecidableEq, Repr

def transRegime (powerAllocated : Bool) : TransRegime :=
  if powerAllocated then .dl153Directly else .thisPortaria

end Law.Acts.Portaria_14_2015.P007
