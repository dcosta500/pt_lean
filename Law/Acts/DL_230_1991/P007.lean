import Law.Common

/-!
# DL 230/91 (EPAL - Empresa Portuguesa das Águas Livres, S. A.), batch 007: reporting, protection strips, statutes

## Articles formalized
* Decreto art. 5 (documents to the Ministers 30 days before the annual general meeting; quarterly fiscal report).
* Decreto art. 14 (10 m "faixas de respeito", licence requirement and mandatory grant, 1,5 m fence cap, tunnel
  measurement, prohibited acts in the inner half of the strip).
* Decreto art. 16 n.º 1 (first general meeting on the 30th day after entry into force or the next business day).
* Anexo (statutes) art. 5 (nominative shares; permitted share-certificate sizes), art. 8 n.ºs 3 e), 4 (20 % of capital
  authorisation threshold; simple majority of votes present), art. 9 (mesa: three members, three-year renewable term,
  holdover), art. 10 (30 days' notice by registered letter), art. 11 (1 vote per 1 000 shares; 51 % first-call quorum
  with the State; 51 % of capital including the State for amendments, merger, etc.), art. 12 (board of five, three-year
  term, chair's casting vote), art. 16 (monthly meetings, quorum, at most one proxy per meeting), art. 18 (fiscal
  council composition, ROC requirement), art. 19 (fiscal council voting), art. 21 (application of profits).

## Modelling choices and readings
* Dates use `Law.Date`; "pelo menos 30 dias antes" / "antecedência mínima de 30 dias" are read as at least 30 whole
  days between sending and meeting (`toDays meeting - toDays sent ≥ 30`).
* Decreto art. 14 n.º 4: "serão sempre deferidos, se outras razões não houver noutras áreas, quando as obras projectadas
  não venham afectar a segurança das condutas ou a qualidade da água" is a mandatory grant; when the work does affect
  safety or quality, the text gives no rule, so the outcome is a judgment input (`authorityDiscretion`).
  n.º 5: the 1,5 m cap applies to "vedações não vazadas"; retaining walls are exempt; open fences are not capped.
  n.º 6: in a tunnel the 10 m is measured from the axis of the conduit, otherwise from the plot boundary.
* Decreto art. 16 n.º 1: the date of entry into force is an input (the decree has no entry-into-force article in the DB);
  "dia útil" is an input predicate; the search for the next business day is bounded (31 days).
  This is a spent one-off transitional rule (1991) but it carries a computable date, so it is formalized.
* Anexo art. 5 n.º 3: the DB text "títulos de 1,10 ou múltiplos de 10 acções" is read as "1, 10 or multiples of 10".
* Anexo art. 11 n.º 1: votes = floor(shares / 1000); a holder of fewer than 1 000 shares has no vote. With the capital of
  10 800 000 000$00 in shares of 1 000$00 (anexo art. 4, same act) there are 10 800 votes in all
  (`totalVotes_eq`). n.º 2 applies "em primeira convocação" only; no second-call quorum is stated (left to the CSC).
* Anexo art. 12/16: board resolutions are by majority of votes cast with the chair's casting vote on a tie; quorum is a
  majority of the five members present or represented; votes by letter (n.º 4) are not counted toward the quorum.
* Anexo art. 21: losses are covered first; then at least 10 % of the remaining profit goes to the legal reserve, capped
  at what is still missing to reach the required amount (that amount is an input, fixed elsewhere by law). The CSC
  art. 294 n.º 1 threshold (half of the distributable profit) is defined locally from the DB.

## Notes (not findings)
* Anexo art. 21 c) lets a dividend below half of the distributable profit pass by three quarters of the votes of the
  shareholders *present or represented*, whereas DL 262/1986 (CSC) art. 294 n.º 1 asks three quarters of the votes
  *corresponding to the capital*. The CSC rule yields to a "diferente cláusula contratual", which the statutes are, so
  this is not a conflict; `dividend_statute_weaker_than_csc` shows the statutes' threshold can be lower.
* Anexo art. 11 n.º 3 (51 % of all votes) always implies the simple majority of anexo art. 8 n.º 4
  (`art11_3_implies_art8_4`), consistent with "sempre que a lei não exija maior número".
* Anexo art. 16 n.º 3 (one proxy per meeting) means a quorum needs at least two administrators physically present
  (`board_quorum_needs_two_present`).
* "alineação" in anexo art. 8 n.º 3 e) is a typo for "alienação".

## Findings
None.

## Left out
Decreto art. 5 n.º 1 b) (which elements are "adequados" — judgment), decreto art. 14 n.ºs 3, 8, 9 (procedure and
references to DL 74/90), decreto art. 16 n.º 2 (holdover of former organs), anexo art. 8 n.ºs 1, 2, 3 a)-d), f), 5
(competences), anexo art. 12 n.º 5 (co-optation), anexo art. 16 n.º 5 (minutes), anexo art. 21 d), e) (criteria left to
the general meeting).
-/

namespace Law.Acts.DL_230_1991.P007

open Law

/-- Whole days from `a` to `b` (0 if `b` is before `a`). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-! ### Decreto art. 5 -/

/-- Source: DL 230/1991 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The board's report, accounts and supporting elements reach the Ministers of Finance and of the Environment in time iff sent at least 30 days before the annual general meeting. -/
def annualDocsInTime (sent agm : Date) : Bool :=
  decide (sent ≤ agm) && decide (30 ≤ daysBetween sent agm)

/-- Source: DL 230/1991 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The fiscal council's summary report is due every quarter: quarter `q` (1..4) of a year is covered iff a report was sent for it. -/
def quarterlyReportsComplete (sentForQuarter : Nat → Bool) : Bool :=
  sentForQuarter 1 && sentForQuarter 2 && sentForQuarter 3 && sentForQuarter 4

/-! ### Decreto art. 14 -/

/-- Source: DL 230/1991 [decreto] art. 14 n.º 1 (vigor 1900-01-01). EPAL must mark its conduit plots with kilometre posts, except plots inside urban agglomerations. -/
def mustMarkPlot (forConduits inUrbanAgglomeration : Bool) : Bool :=
  forConduits && !inUrbanAgglomeration

/-- Source: DL 230/1991 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Width of the "faixa de respeito", in centimetres: 10 m. -/
def stripWidthCm : Nat := 1000

/-- Source: DL 230/1991 [decreto] art. 14 n.ºs 2, 6 (vigor 1900-01-01). A point lies in the protection strip iff its distance (cm) from the reference line is at most 10 m; the reference is the conduit axis for tunnels and the plot boundary otherwise (the caller supplies both distances). -/
def inProtectionStrip (inTunnel : Bool) (distFromPlotCm distFromAxisCm : Nat) : Bool :=
  if inTunnel then decide (distFromAxisCm ≤ stripWidthCm) else decide (distFromPlotCm ≤ stripWidthCm)

/-- Source: DL 230/1991 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Works in the strip are lawful only with a licence. -/
def worksAllowed (inStrip licensed : Bool) : Bool := !inStrip || licensed

/-- Source: DL 230/1991 [decreto] art. 14 n.º 4 (vigor 1900-01-01). A complete licence request (memória descritiva, planta topográfica, projecto) is always granted when no other area objects and the works affect neither conduit safety nor water quality; otherwise the text leaves the outcome open (`authorityDiscretion`). -/
def licenceGranted (complete otherAreaObjects affectsSafetyOrQuality authorityDiscretion : Bool) : Bool :=
  complete && (if !otherAreaObjects && !affectsSafetyOrQuality then true else authorityDiscretion)

/-- Source: DL 230/1991 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Fence height check (cm): solid ("não vazada") fences may not exceed 1,5 m; retaining or revetment walls may have the height their function needs. -/
def fenceAllowed (solid retainingWall : Bool) (heightCm : Nat) : Bool :=
  retainingWall || !solid || decide (heightCm ≤ 150)

/-- Source: DL 230/1991 [decreto] art. 14 n.º 7 (vigor 1900-01-01). In the half of the strip adjoining EPAL's plot (the first 5 m), unlined ditches, manure deposits, plantations and acts that may affect water quality are prohibited. -/
def actProhibitedInInnerHalf (distFromPlotCm : Nat)
    (unlinedDitch manure planting affectsQuality : Bool) : Bool :=
  decide (distFromPlotCm ≤ stripWidthCm / 2) && (unlinedDitch || manure || planting || affectsQuality)

theorem licence_mandatory (otherDisc : Bool) :
    licenceGranted true false false otherDisc = true := by
  cases otherDisc <;> rfl

theorem fence_cap_only_solid (h : Nat) : fenceAllowed false false h = true := by
  simp [fenceAllowed]

/-! ### Decreto art. 16 -/

/-- First day `d`, `d+1`, ... (at most `fuel` steps) that is a business day; `d + fuel` if none. -/
def nextBusinessDay (isBusiness : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => if isBusiness d then d else nextBusinessDay isBusiness (d.addDays 1) n

/-- Source: DL 230/1991 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The first general meeting of EPAL, S. A. is held on the 30th day after entry into force, or the first business day after it. -/
def firstMeetingDate (isBusiness : Date → Bool) (entryIntoForce : Date) : Date :=
  nextBusinessDay isBusiness (entryIntoForce.addDays 30) 31

/-! ### Anexo art. 4, 5 -/

/-- Source: DL 230/1991 [anexo] art. 4 n.ºs 1, 2 (vigor 1900-01-01). Number of shares: capital 10 800 000 000$00 in shares of 1 000$00. -/
def totalShares : Nat := 10800000000 / 1000

/-- Source: DL 230/1991 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Permitted sizes of a share certificate: 1, 10 or a multiple of 10, up to 100 000 shares. -/
def validCertificateSize (n : Nat) : Bool :=
  n == 1 || (n ≠ 0 && n % 10 == 0 && n ≤ 100000)

/-- Source: DL 230/1991 [anexo] art. 5 n.ºs 1, 3 (vigor 1900-01-01). Shares are always nominative; certificates are issued only at the request and expense of the holders. -/
def shareFormValid (nominative requestedByHolder issuedCertificate : Bool) : Bool :=
  nominative && (!issuedCertificate || requestedByHolder)

theorem no_certificate_of_2_to_9 : ∀ n, n < 10 → 2 ≤ n → validCertificateSize n = false := by
  decide

/-! ### Anexo art. 8, 11 -/

/-- Source: DL 230/1991 [anexo] art. 8 n.º 3 e) (vigor 1900-01-01). Acquisition or disposal of real estate or holdings, or an investment, needs general-meeting authorisation iff its individual value exceeds 20 % of the share capital. -/
def needsAGAuthorisation (value capital : Cents) : Bool :=
  decide (value * 100 > capital * 20)

/-- Source: DL 230/1991 [anexo] art. 11 n.º 1 (vigor 1900-01-01). One vote per 1 000 shares. -/
def votesOf (shares : Nat) : Nat := shares / 1000

/-- Source: DL 230/1991 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Ordinary resolution: majority of the votes of the shares present or represented. -/
def ordinaryPasses (yes present : Nat) : Bool := decide (2 * yes > present)

/-- Source: DL 230/1991 [anexo] art. 11 n.º 2 (vigor 1900-01-01). First-call quorum: holders of at least 51 % of the capital present or represented, the State among them. -/
def firstCallQuorum (capitalPresent capitalTotal : Nat) (statePresent : Bool) : Bool :=
  statePresent && decide (capitalPresent * 100 ≥ capitalTotal * 51)

/-- Source: DL 230/1991 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Amendment of the statutes, merger, division, transformation or dissolution: at least 51 % of the votes corresponding to the capital, always including the votes of the State's shares (all of them in favour), at first or second call. -/
def qualifiedPasses (yes totalVotes : Nat) (stateVotesAllYes : Bool) : Bool :=
  stateVotesAllYes && decide (yes * 100 ≥ totalVotes * 51)

theorem totalVotes_eq : votesOf totalShares = 10800 := by decide

theorem below_1000_no_vote (s : Nat) (h : s < 1000) : votesOf s = 0 := by
  simp [votesOf]; omega

theorem art11_3_implies_art8_4 (yes present total : Nat) (st : Bool)
    (hp : present ≤ total) (htot : 0 < total)
    (h : qualifiedPasses yes total st = true) : ordinaryPasses yes present = true := by
  simp [qualifiedPasses] at h
  simp [ordinaryPasses]
  omega

/-! ### Anexo art. 9, 10, 12, 18 (terms and composition) -/

/-- Source: DL 230/1991 [anexo] art. 9 n.ºs 1, 2 (vigor 1900-01-01); art. 12 n.º 2; art. 18 n.º 1. A three-year mandate starting in year `y` ends in year `y + 3`; members stay in office after that until their successors take office. -/
def inOffice (startYear year : Nat) (successorTookOffice : Bool) : Bool :=
  decide (startYear ≤ year) && (decide (year < startYear + 3) || !successorTookOffice)

/-- Source: DL 230/1991 [anexo] art. 9 n.º 1 (vigor 1900-01-01). The mesa has a chair, a vice-chair and a secretary. -/
def mesaSize : Nat := 3

/-- Source: DL 230/1991 [anexo] art. 10 n.ºs 1, 2 (vigor 1900-01-01). A general meeting is validly convened iff registered letters go to every shareholder (for the State, to its representative and to both Ministers) at least 30 days ahead. -/
def convocationValid (sent meeting : Date) (allShareholdersByRegisteredLetter stateRepAndMinisters : Bool) : Bool :=
  allShareholdersByRegisteredLetter && stateRepAndMinisters && decide (sent ≤ meeting) &&
    decide (30 ≤ daysBetween sent meeting)

/-- Source: DL 230/1991 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The board has five administrators. -/
def boardSize : Nat := 5

/-- Source: DL 230/1991 [anexo] art. 18 n.ºs 1, 2 (vigor 1900-01-01). Fiscal council: a chair and two effective members plus one alternate; one effective member and the alternate are statutory auditors (ROC). -/
def fiscalCouncilValid (effective alternates rocAmongVogais : Nat) (alternateIsROC : Bool) : Bool :=
  effective == 3 && alternates == 1 && decide (1 ≤ rocAmongVogais) && alternateIsROC

/-! ### Anexo art. 12, 16, 19 (voting in the organs) -/

/-- Source: DL 230/1991 [anexo] art. 12 n.º 4 (vigor 1900-01-01); art. 16 n.º 2. Outcome of a board vote: majority of votes cast; on a tie the chair's casting vote decides. -/
def boardResolutionPasses (yes no : Nat) (chairVotesYes : Bool) : Bool :=
  decide (yes > no) || (yes == no && yes > 0 && chairVotesYes)

/-- Source: DL 230/1991 [anexo] art. 16 n.ºs 2, 3 (vigor 1900-01-01). Board quorum: a majority of the five members present or represented, with at most one represented administrator per meeting. -/
def boardQuorum (physicallyPresent represented : Nat) : Bool :=
  decide (represented ≤ 1) && decide (2 * (physicallyPresent + represented) > boardSize)

/-- Source: DL 230/1991 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Ordinary board meetings at least monthly, read as: every calendar month (1..12) of the year has an ordinary meeting. -/
def monthlyMeetingsKept (meetingInMonth : Nat → Bool) : Bool :=
  (List.range 12).all (fun i => meetingInMonth (i + 1))

/-- Source: DL 230/1991 [anexo] art. 16 n.º 1 (vigor 1900-01-01). An extraordinary meeting is convened by the chair on his own initiative or at the request of another administrator or of the fiscal council. -/
def extraordinaryConvened (chairInitiative adminRequest fiscalCouncilRequest chairConvenes : Bool) : Bool :=
  chairConvenes && (chairInitiative || adminRequest || fiscalCouncilRequest)

/-- Source: DL 230/1991 [anexo] art. 19 (vigor 1900-01-01). Fiscal council resolution: a majority of the members in office present, majority of votes cast, the chair's casting vote on a tie. -/
def fiscalCouncilPasses (inOfficeCount present yes no : Nat) (chairVotesYes : Bool) : Bool :=
  decide (2 * present > inOfficeCount) && boardResolutionPasses yes no chairVotesYes

theorem board_quorum_needs_two_present (p r : Nat) (h : boardQuorum p r = true) : 2 ≤ p := by
  simp [boardQuorum, boardSize] at h
  omega

/-! ### Anexo art. 21 (profits) -/

/-- Source: DL 262/1986 [anexo] art. 294 n.º 1 (vigor 2006-06-30). Half of the distributable profit must be distributed unless a contractual clause or a three-quarter majority of the votes corresponding to the capital decides otherwise. -/
def cscDividendWaiverPasses (yes totalVotes : Nat) : Bool := decide (4 * yes ≥ 3 * totalVotes)

/-- Source: DL 230/1991 [anexo] art. 21 a), b) (vigor 1900-01-01). Profit left after covering prior losses, and the minimum transfer to the legal reserve: 10 % of it, capped at what is still missing to reach the required amount (exact, in units of 10⁻⁵ cent). -/
def minLegalReserveTransfer (profit priorLosses reserveNow reserveRequired : Cents) : Int :=
  let afterLosses := max 0 (profit - max 0 priorLosses)
  min (scaled afterLosses 10000) (max 0 (reserveRequired - reserveNow) * 100000)

/-- Source: DL 230/1991 [anexo] art. 21 c) (vigor 1900-01-01). A dividend below half of the distributable profit (CSC art. 294 n.º 1) needs three quarters of the votes of the shareholders present or represented; otherwise a simple majority suffices. -/
def dividendResolutionPasses (dividend distributable : Cents) (yes present : Nat) : Bool :=
  if 2 * dividend < distributable then decide (4 * yes ≥ 3 * present) else ordinaryPasses yes present

theorem reserve_transfer_nonneg (p l n r : Cents) : 0 ≤ minLegalReserveTransfer p l n r := by
  simp only [minLegalReserveTransfer, scaled]
  unfold Cents at *
  omega

theorem reserve_stops_when_full (p l n r : Cents) (h : r ≤ n) : minLegalReserveTransfer p l n r = 0 := by
  simp only [minLegalReserveTransfer, scaled]
  unfold Cents at *
  omega

/-- With 75 % of the votes present but well under 75 % of the capital, the statutes approve a reduced dividend that
the CSC default rule would not. -/
theorem dividend_statute_weaker_than_csc :
    dividendResolutionPasses 100 1000 7500 10000 = true ∧ cscDividendWaiverPasses 7500 10800 = false := by
  decide

end Law.Acts.DL_230_1991.P007
