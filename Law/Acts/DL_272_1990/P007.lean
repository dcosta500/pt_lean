import Law.Common

/-!
# DL 272/1990 — Crédito Predial Português, S. A. (transformation decree and Estatutos), batch 007

The DB holds the decree body and the annexed Estatutos under the same context `[corpo]`, so labels 5, 6 and 7
occur twice (decree articles and Estatutos articles). Both are formalized here; docstrings say which one.

## Articles formalized
Decree body: art. 5 (registration within 30 days of entry into force, free of fees), art. 6 (transitional boards,
general meeting convened within 30 days of publication), art. 7 (accounts to the Ministry of Finance ≥ 30 days
before the annual meeting; quarterly report of the conselho fiscal).
Estatutos: art. 5 (registered shares, certificate denominations), art. 6 (three-year renewable terms, holding
over until replaced), art. 7 (one vote per 100 shares, attendance only by voters, eight-day transfer freeze),
art. 9 (proxy deadline ≤ 8 days before the meeting), art. 13 (board quorum, single representation),
art. 14 (profit share of directors ≤ 1 % of profits net of the legal reserve).

## Modelling choices and readings
* Dates use `Law.Date`; day counts via `toDays`. Publication date 1990-09-07 is taken from the DB header of the
  decree. The decree's date of entry into force is not in this batch and is an input.
* "Nos 30 dias seguintes" = the event lies on one of the days t+1 … t+30 (the event day itself is also accepted
  if it is t; immaterial).
* "pelo menos 30 dias antes": send date + 30 ≤ meeting date.
* Estatutos art. 7 n.º 3 "durante os oito dias que precedem a reunião ... em primeira convocação": transfers
  dated on days M−8 … M−1 (M = first-call date) are disregarded.
* Estatutos art. 9: "prazo, não superior a oito dias antes da reunião": the notice may fix p ≤ 8 days; a proxy is
  on time iff received at the latest on day M − p. With no deadline fixed, any receipt up to the meeting counts.
* Estatutos art. 13 n.º 2 "Não é permitida a representação de mais de um administrador em cada reunião" has two
  readings: (A) at most one absent director may be represented at a meeting; (B) each director may represent at
  most one other. Reading A is the main one; `board_readings_differ` gives a case where they part.
* Estatutos art. 14 n.º 2: profits and the legal reserve in cents; the cap is exact (scaled, 10⁻⁵ cent).
* Votes = ⌊shares / 100⌋ (art. 7 n.º 2). A holder of fewer than 100 shares has no vote and, by n.º 1, may not
  attend (`small_holder_excluded`). This is a deliberate design, not a finding.

## Notes (not findings)
* Decree art. 7 numbers both paragraphs "1 -"; the second is evidently n.º 2 (DB/drafting artefact).
* Decree art. 5 n.º 1, n.º 3, art. 6 n.º 1 / 3 and Estatutos art. 6 n.º 1-2 are organisational; they are encoded
  only where a decidable condition exists (transitional composition as a Bool function).
* Estatutos art. 5 n.º 4 refers to CSC art. 341 (not read; not encoded beyond a Bool flag).

## Findings
None.

## Left out
The approval of the Estatutos itself, "nos termos da lei comercial" (future amendments), the content of the
"elementos adequados" in decree art. 7 n.º 1 b) (judgment), the "prazo mínimo permitido por lei" in art. 6 n.º 2.
-/

namespace Law.Acts.DL_272_1990.P007

open Law

/-! ## Decree body -/

/-- Publication date of DL 272/90 (DR I série n.º 207, 1990-09-07), from the DB header. -/
def publicationDate : Date := ⟨1990, 9, 7⟩

/-- `event` lies within the `k` days following `start` (inclusive of day `start + k`). -/
def withinDaysAfter (start event : Date) (k : Nat) : Bool :=
  start.toDays ≤ event.toDays && event.toDays ≤ start.toDays + k

/-- Source: DL 272/1990 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Registration of the transformation and Estatutos:
effective towards third parties regardless of registration; done ex officio, free of fees, within 30 days of entry
into force (an input). Returns (effective towards third parties, registration on time). -/
def registration (entryIntoForce : Date) (registeredOn : Option Date) : Bool × Bool :=
  (true, match registeredOn with
         | some d => withinDaysAfter entryIntoForce d 30
         | none => false)

/-- Source: DL 272/1990 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Fees and emoluments due for that registration
(cents): none. -/
def registrationFees : Cents := 0

/-- Source: DL 272/1990 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Until the corporate bodies are elected, the former
management board / supervisory committee act as board of directors / conselho fiscal. `true` = former body sits. -/
def transitionalBodySits (bodiesElected : Bool) : Bool := !bodiesElected

/-- Source: DL 272/1990 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The board must convene the general meeting within
30 days after publication (1990-09-07). -/
def conveningOnTime (convenedOn : Date) : Bool := withinDaysAfter publicationDate convenedOn 30

/-- Source: DL 272/1990 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Accounts and management report (a) and other
elements (b) must reach the Ministry of Finance at least 30 days before the annual general meeting. -/
def accountsSentOnTime (sentOn meeting : Date) (sentReportAndAccounts sentOtherElements : Bool) : Bool :=
  sentReportAndAccounts && sentOtherElements && sentOn.toDays + 30 ≤ meeting.toDays

/-- Source: DL 272/1990 [corpo] art. 7 n.º 1 (second paragraph, i.e. n.º 2) (vigor 1900-01-01). The conselho fiscal
reports quarterly: compliant over a year iff a report was sent in each of the four quarters. -/
def quarterlyReportsCompliant (sentInQuarter : Fin 4 → Bool) : Bool :=
  sentInQuarter 0 && sentInQuarter 1 && sentInQuarter 2 && sentInQuarter 3

/-! ## Estatutos -/

/-- Source: DL 272/1990 [corpo] art. 5 n.º 1-3 (Estatutos, vigor 1900-01-01). Allowed share certificate
denominations: 1, 5, 10, 50, 100 and multiples of 100 up to 100000. -/
def validCertificate (n : Nat) : Bool :=
  n == 1 || n == 5 || n == 10 || n == 50 || (n % 100 == 0 && 100 ≤ n && n ≤ 100000)

/-- Source: DL 272/1990 [corpo] art. 5 n.º 1 (Estatutos, vigor 1900-01-01). Shares are registered; conversion into
bearer shares is not allowed. -/
def conversionToBearerAllowed : Bool := false

/-- Source: DL 272/1990 [corpo] art. 6 n.º 3 (Estatutos, vigor 1900-01-01). Terms of three years, renewable;
the president of the board is chosen among the directors by the electing general meeting (n.º 2). -/
def termYears : Nat := 3

/-- Source: DL 272/1990 [corpo] art. 6 n.º 4 (Estatutos, vigor 1900-01-01). Holding over: in office iff elected and
no successor elected yet (the end of the three-year term alone does not end office). -/
def inOffice (elected successorElected : Bool) : Bool := elected && !successorElected

/-- Source: DL 272/1990 [corpo] art. 7 n.º 2 (Estatutos, vigor 1990-09-29). One vote per 100 shares. -/
def votes (shares : Nat) : Nat := shares / 100

/-- Source: DL 272/1990 [corpo] art. 7 n.º 1 (Estatutos, vigor 1990-09-29). Only shareholders with voting rights
make up and may attend the general meeting. -/
def mayAttend (shares : Nat) : Bool := votes shares > 0

/-- Source: DL 272/1990 [corpo] art. 7 n.º 3 (Estatutos, vigor 1990-09-29). A share transfer dated `t` is disregarded
for a meeting whose first call is on `m` iff it falls in the eight days preceding the meeting. -/
def transferDisregarded (t m : Date) : Bool :=
  t.toDays < m.toDays && m.toDays ≤ t.toDays + 8

/-- Source: DL 272/1990 [corpo] art. 9 (Estatutos, vigor 1900-01-01). The notice may fix a deadline of at most eight
days before the meeting for proxies; `none` = no deadline fixed. -/
def proxyDeadlineValid (p : Option Nat) : Bool :=
  match p with
  | some k => k ≤ 8
  | none => true

/-- Source: DL 272/1990 [corpo] art. 9 (Estatutos, vigor 1900-01-01). A proxy received on `r` is on time for a
meeting on `m` under a valid deadline `p` (days before the meeting). -/
def proxyOnTime (p : Option Nat) (r m : Date) : Bool :=
  proxyDeadlineValid p &&
  match p with
  | some k => r.toDays + k ≤ m.toDays
  | none => r.toDays ≤ m.toDays

/-- Source: DL 272/1990 [corpo] art. 13 n.º 1-2 (Estatutos, vigor 1900-01-01). Board quorum, reading A: a majority of
the `members` present or represented, and at most one director represented at the meeting. -/
def boardMayDeliberate (members present represented : Nat) : Bool :=
  represented ≤ 1 && 2 * (present + represented) > members

/-- Source: DL 272/1990 [corpo] art. 13 n.º 2 (Estatutos, vigor 1900-01-01). Reading B: each present director holds
at most one proxy (`proxies` lists the number of represented colleagues per proxy holder). -/
def boardMayDeliberateB (members present : Nat) (proxies : List Nat) : Bool :=
  proxies.all (· ≤ 1) && proxies.length ≤ present &&
  2 * (present + proxies.foldl (· + ·) 0) > members

/-- Source: DL 272/1990 [corpo] art. 14 n.º 1 (Estatutos, vigor 1900-01-01). Directors' pay is fixed by the general
meeting or by a shareholders' committee it appoints for three-year periods. -/
def remunerationCommitteePeriodYears : Nat := 3

/-- Source: DL 272/1990 [corpo] art. 14 n.º 2 (Estatutos, vigor 1900-01-01). The profit share of directors may not
exceed, in total, 1 % (1000 milli-percent) of the year's profits minus the legal reserve. Compared exactly in
units of 10⁻⁵ cent. -/
def profitShareAllowed (totalShare profits legalReserve : Cents) : Bool :=
  decide (0 ≤ totalShare) && decide (totalShare * 100000 ≤ scaled (profits - legalReserve) 1000)

/-! ## Theorems -/

/-- Holders of fewer than 100 shares have no vote and may not attend. -/
theorem small_holder_excluded (s : Nat) (h : s < 100) : mayAttend s = false := by
  simp [mayAttend, votes, Nat.div_eq_of_lt h]

/-- Votes are monotone in shares, and 100 extra shares give exactly one extra vote. -/
theorem votes_step (s : Nat) : votes (s + 100) = votes s + 1 := by
  simp [votes, Nat.add_div_right]

/-- With no profit net of the legal reserve, no profit share is allowed except zero. -/
theorem no_net_profit_no_share (t p r : Cents) (h : p ≤ r) (ht : 0 < t) :
    profitShareAllowed t p r = false := by
  unfold profitShareAllowed scaled
  unfold Cents at *
  have : (p - r) * 1000 ≤ 0 := Int.mul_nonpos_of_nonpos_of_nonneg (by omega) (by decide)
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; omega

/-- Certificates of 150 shares are not allowed, nor beyond 100000. -/
theorem certificate_gaps : validCertificate 150 = false ∧ validCertificate 100100 = false ∧
    validCertificate 100000 = true := by decide

/-- Under reading A, a board of `n` needs at least ⌊n/2⌋ directors physically present (one may be represented). -/
theorem board_needs_present (n p r : Nat) (h : boardMayDeliberate n p r = true) : 2 * (p + 1) > n := by
  simp [boardMayDeliberate] at h; omega

/-- The readings of art. 13 n.º 2 part: a 5-member board with 2 present, each holding one proxy. -/
theorem board_readings_differ :
    boardMayDeliberate 5 2 2 = false ∧ boardMayDeliberateB 5 2 [1, 1] = true := by decide

/-- A transfer on the eve of the meeting is disregarded; one nine days before is not. -/
theorem transfer_window :
    transferDisregarded ⟨1991, 3, 21⟩ ⟨1991, 3, 22⟩ = true ∧
    transferDisregarded ⟨1991, 3, 14⟩ ⟨1991, 3, 22⟩ = true ∧
    transferDisregarded ⟨1991, 3, 13⟩ ⟨1991, 3, 22⟩ = false := by decide

/-- A proxy deadline of nine days is not allowed. -/
theorem proxy_nine_days_invalid (r m : Date) : proxyOnTime (some 9) r m = false := by
  simp [proxyOnTime, proxyDeadlineValid]

/-- Convening on 1990-10-07 is on time; 1990-10-08 is late. -/
theorem convening_edge :
    conveningOnTime ⟨1990, 10, 7⟩ = true ∧ conveningOnTime ⟨1990, 10, 8⟩ = false := by decide

end Law.Acts.DL_272_1990.P007
