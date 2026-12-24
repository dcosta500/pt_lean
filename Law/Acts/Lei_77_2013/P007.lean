import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Auxiliares

/-!
# Lei 77/2013 (Comissão para o Acompanhamento dos Auxiliares da Justiça, CAAJ), batch 007

## Articles formalized (all `[corpo]`)
* art. 8 (n.º 2: appeal against CAAJ disciplinary sanctions and contraordenações within 20 days of notification;
  n.ºs 1 and 3 are organisational and carried as context only),
* art. 9 (órgão de gestão: 1 president + 2 vogais, five-year term renewable once, CRESAP opinion required),
* art. 10 b) (annual documents submitted by 31 March of the following year; the other items are competences),
* art. 13 (órgão de gestão meetings: extraordinary convening, quorum, majorities, president's mandatory vote,
  non-voting participants),
* art. 15 (pay equiparation of president / vogais to direção superior 1.º / 2.º grau),
* art. 18 (fiscal único: ROC, three-year non-renewable term, pay ceiling 1/2 of the direção superior 1.º grau
  monthly salary, paid 12 times a year),
* art. 21 (conselho consultivo: 15 members by n.º 1, three-year term, at most two successive terms),
* art. 23 (conselho consultivo: convening, quorum of half the members, simple majority of those present),
* art. 25 and art. 27 (directors of the comissões de fiscalização / disciplina: pay equiparation, renewable
  five-year term, five-year cooling-off, causes of cessation; art. 27 n.º 5 disciplinary teams of three),
* art. 34 (staff pay ceiling = direção intermédia 1.º grau; ministerial approval within 60 days, else tacit),
* art. 38 (entry into force 30 days after publication; publication 2013-11-21 per the DR header in the DB).

## Modelling choices and readings
* Pay levels of the public-administration grades (direção superior 1.º/2.º grau, direção intermédia 1.º grau)
  are parameters (`PayScale`, monthly cents); the act only equiparates.
* Art. 34 n.º 2 does not state a counting rule; days are counted as plain calendar days from the
  trigger (`Date.toDays`).
* Art. 8 n.º 2: the appeal is an act in court, so the end of the 20 days passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the
  application may be filed during the judicial holidays, so they are not equated to Sundays.
* Art. 9 n.º 1 «renovável por uma vez»: at most one earlier term in the órgão de gestão (two terms, 10 years).
  Art. 21 n.º 3: at most two *successive* three-year terms (a break resets the count).
* Art. 13 «maioria dos votos dos membros presentes» = more than half of the voting members present
  (`Votes.absPresent`); only the president and the two vogais vote (n.ºs 4–6 participants have no vote).
* Art. 23 «maioria simples dos votos dos membros presentes» has two readings: more votes for than against
  (`Votes.plurality`) or more than half of those present (`Votes.absPresent`). Both are encoded and
  `cc_readings_min_votes` gives the gap at the minimum quorum. «pelo menos, metade» is `2·p ≥ N`.
* Art. 21: the council has 15 members by n.º 1 (a + b–l + m + n = 1 + 11 + 2 + 1); n.º 4 lets it co-opt new
  entities, so the size `N` is a parameter in the art. 23 rules.
* Art. 25/27 n.º 3 cooling-off: an auxiliar activity that ended on or after the date five years before the
  designation disqualifies (`fiveYearsBefore` keeps day/month; for 29 February the comparison by `Date.key`
  still orders correctly).
* Judgment facts (idoneidade, independência, competência, «reconhecido mérito», breach of duties) are `Bool`
  inputs.

## Notes (not findings)
* Art. 9 (renewable once) and art. 25/27 (renewable without limit) give different term limits for the
  board and for the commission directors; `term_limits` states the table. Deliberate design, not an error.
* Art. 13 n.º 3: with the president absent, matters a)–c) cannot be approved at all, and with only two members
  present every deliberation needs both votes (`special_needs_president`, `two_present_unanimity`).
* Art. 34 caps staff pay at the same grade to which arts. 25/27 equiparate the commission directors
  (`staff_cap_eq_director_pay`).
* Art. 27 n.º 5 requires an outsider with experience in agentes de execução in every disciplinary team, although
  the commission disciplines all auxiliares da justiça; a policy choice, not an inconsistency.

## Findings
None.

## Left out
Art. 8 n.ºs 1 and 3, art. 10 (other than b)), art. 13 n.ºs 7–9, art. 21 n.º 4, art. 23 n.º 3, art. 25 n.ºs 5–7,
art. 27 n.ºs 6–7: organisational (jurisdiction, tutela, competences, minutes, selection by the board).
-/

namespace Law.Acts.Lei_77_2013.P007

open Law Law.Majorias

/-! ## Art. 38 — entry into force -/

/-- Source: Lei 77/2013 [corpo] art. 38 (vigor 1900-01-01). Publication date (DR n.º 226/2013, 2013-11-21). -/
def publication : Date := ⟨2013, 11, 21⟩

/-- Source: Lei 77/2013 [corpo] art. 38 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_date : entryIntoForce = ⟨2013, 12, 21⟩ := by decide +kernel

/-! ## Art. 8 n.º 2 — appeal against CAAJ sanctions -/

/-- Kinds of CAAJ decision against an auxiliar da justiça. -/
inductive Decision
  | disciplinarySanction
  | contraordenacao
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 77/2013 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Days to bring the appeal to the administrative courts. -/
def appealDays : Nat := 20

/-- Source: Lei 77/2013 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Appeal to the administrative courts against a
CAAJ disciplinary sanction or contraordenação applied to an auxiliar, filed within 20 days of notification. -/
def appealAdmissible (d : Decision) (toAuxiliar : Bool) (notified filed : Date) : Bool :=
  (d == .disciplinarySanction || d == .contraordenacao) && toAuxiliar &&
  decide (notified.toDays ≤ filed.toDays) &&
  decide (filed.toDays ≤ Prazos.ccEndJuizo Prazos.calendario notified.toDays appealDays)

/-- The 20 days end on 27 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map
    (appealAdmissible .disciplinarySanction true ⟨2025, 7, 7⟩) = [true, false] := by
  decide +kernel

/-- For a sanction or contraordenação, the appeal window runs from the notification to the passed
end of the 20 days. -/
theorem appeal_window (d : Decision) (h : d ≠ .other) (n f : Date) :
    appealAdmissible d true n f = true ↔
      n.toDays ≤ f.toDays ∧ f.toDays ≤ Prazos.ccEndJuizo Prazos.calendario n.toDays 20 := by
  cases d <;> simp_all [appealAdmissible, appealDays]

/-! ## Art. 9 — órgão de gestão -/

/-- Source: Lei 77/2013 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Board: one president and two vogais. -/
def boardSize : Nat := 3

/-- Source: Lei 77/2013 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Term of the board members, in years. -/
def boardTermYears : Nat := 5

/-- Source: Lei 77/2013 [corpo] art. 9 n.ºs 1–2 (vigor 1900-01-01). A board designation is valid: by RCM on
proposal of the justice minister, the proposal carrying the CRESAP opinion, the candidate of recognised
idoneidade, independência and competência, and at most one earlier term (renewable once). -/
def boardDesignationValid (byRCM proposalByJusticeMinister cresapOpinion idoneo independente competente : Bool)
    (priorTerms : Nat) : Bool :=
  byRCM && proposalByJusticeMinister && cresapOpinion && idoneo && independente && competente &&
  decide (priorTerms ≤ 1)

/-! ## Art. 10 b) — annual documents -/

/-- Source: Lei 77/2013 [corpo] art. 10 b) (vigor 1900-01-01). Deadline (31 March of the following year) to submit
the activity plan, budget, activity report, balance sheet and account of year `y` to the justice minister. -/
def annualDocsDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Lei 77/2013 [corpo] art. 10 b) (vigor 1900-01-01). Submission of year `y` documents is on time. -/
def annualDocsOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ annualDocsDeadline y)

/-! ## Art. 13 — board meetings and deliberations -/

/-- Source: Lei 77/2013 [corpo] art. 13 n.º 1 (vigor 1900-01-01). An extraordinary meeting is convened by the
president, on his own initiative or at the request of both vogais. -/
def extraordinaryConvened (presidentConvenes ownInitiative vogaisRequesting : Bool) (nVogaisRequesting : Nat) : Bool :=
  presidentConvenes && (ownInitiative || (vogaisRequesting && decide (nVogaisRequesting = 2)))

/-- Matters of art. 13 n.º 3 a)–c) (regulations, recommendations, generic opinions; draft normative acts;
budget, activity plan and accounts) versus any other matter. -/
inductive Matter
  | special
  | ordinary
  deriving DecidableEq, Repr

/-- A board vote: who of the three voting members is present and votes in favour. -/
structure BoardVote where
  presPresent : Bool
  presFor : Bool
  vogaisPresent : Nat
  vogaisFor : Nat
  deriving Repr

/-- Well-formed vote: at most 2 vogais, those in favour are present, an absent president does not vote. -/
def BoardVote.wf (v : BoardVote) : Prop :=
  v.vogaisPresent ≤ 2 ∧ v.vogaisFor ≤ v.vogaisPresent ∧ (v.presFor = true → v.presPresent = true)

def BoardVote.present (v : BoardVote) : Nat := (if v.presPresent then 1 else 0) + v.vogaisPresent
def BoardVote.inFavour (v : BoardVote) : Nat := (if v.presFor then 1 else 0) + v.vogaisFor

/-- Source: Lei 77/2013 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Quorum: majority of the board's members. -/
def boardQuorum (v : BoardVote) : Prop := Votes.quorumReg boardSize v.present

/-- Source: Lei 77/2013 [corpo] art. 13 n.ºs 2–3 (vigor 1900-01-01). A board deliberation passes: quorum, majority
of the votes of those present, and for matters a)–c) the president's vote in favour. -/
def boardPasses (m : Matter) (v : BoardVote) : Prop :=
  boardQuorum v ∧ Votes.absPresent v.present v.inFavour ∧ (m = .special → v.presFor = true)

instance (m : Matter) (v : BoardVote) : Decidable (boardPasses m v) := by
  unfold boardPasses boardQuorum Votes.quorumReg Votes.absPresent; infer_instance

theorem special_needs_president (v : BoardVote) (w : v.wf) (h : v.presPresent = false) :
    ¬ boardPasses .special v := by
  intro ⟨_, _, hp⟩
  have := w.2.2 (hp rfl)
  simp_all

/-- With exactly two members present, any deliberation needs both of them. -/
theorem two_present_unanimity (m : Matter) (v : BoardVote) (w : v.wf) (h2 : v.present = 2)
    (hp : boardPasses m v) : v.inFavour = 2 := by
  obtain ⟨pp, pf, vp, vf⟩ := v
  obtain ⟨hv, hf, hpf⟩ := w
  obtain ⟨_, ha, _⟩ := hp
  simp only [Votes.absPresent, BoardVote.present, BoardVote.inFavour] at ha h2 hv hf hpf ⊢
  cases pp <;> cases pf <;> simp_all <;> omega

/-- The president alone can block a special matter even if both vogais vote for it. -/
theorem president_veto_special :
    boardPasses .ordinary ⟨true, false, 2, 2⟩ ∧ ¬ boardPasses .special ⟨true, false, 2, 2⟩ := by decide

/-! ## Pay (arts. 15, 18 n.º 3, 25 n.º 1, 27 n.º 1, 34 n.º 1) -/

/-- Monthly pay of the public-administration grades used by the act (parameters, cents). -/
structure PayScale where
  dirSup1 : Cents
  dirSup2 : Cents
  dirInt1 : Cents

/-- Source: Lei 77/2013 [corpo] art. 15 (vigor 1900-01-01). President's pay: direção superior 1.º grau. -/
def presidentPay (p : PayScale) : Cents := p.dirSup1

/-- Source: Lei 77/2013 [corpo] art. 15 (vigor 1900-01-01). Vogal's pay: direção superior 2.º grau. -/
def vogalPay (p : PayScale) : Cents := p.dirSup2

/-- Source: Lei 77/2013 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Fiscal único's monthly pay, fixed in the act of
designation, is at most half the direção superior 1.º grau monthly salary, paid 12 times a year. -/
def fiscalPayOk (p : PayScale) (monthly : Cents) (paymentsPerYear : Nat) : Prop :=
  0 ≤ monthly ∧ 2 * monthly ≤ p.dirSup1 ∧ paymentsPerYear = 12

/-- Source: Lei 77/2013 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Director of the comissão de fiscalização:
direção intermédia 1.º grau. -/
def fiscalizacaoDirectorPay (p : PayScale) : Cents := p.dirInt1

/-- Source: Lei 77/2013 [corpo] art. 27 n.º 1 (vigor 2024-04-01). Director of the comissão de disciplina:
direção intermédia 1.º grau. -/
def disciplinaDirectorPay (p : PayScale) : Cents := p.dirInt1

/-- Source: Lei 77/2013 [corpo] art. 34 n.º 1 (vigor 1900-01-01). The staff pay statute may not fix amounts above
those of direção intermédia 1.º grau. -/
def staffPayOk (p : PayScale) (amount : Cents) : Prop := amount ≤ p.dirInt1

/-- The fiscal único's annual pay is at most six months of the president's pay. -/
theorem fiscal_annual_le_six_president (p : PayScale) (m : Cents) (n : Nat) (h : fiscalPayOk p m n) :
    (n : Int) * m ≤ 6 * presidentPay p := by
  obtain ⟨h0, h1, rfl⟩ := h
  unfold presidentPay; unfold Cents at *; omega

theorem staff_cap_eq_director_pay (p : PayScale) (a : Cents) :
    staffPayOk p a ↔ a ≤ fiscalizacaoDirectorPay p ∧ a ≤ disciplinaDirectorPay p := by
  unfold staffPayOk fiscalizacaoDirectorPay disciplinaDirectorPay; simp

/-! ## Art. 18 — fiscal único -/

/-- Source: Lei 77/2013 [corpo] art. 18 n.ºs 1–2 (vigor 1900-01-01). Designation of the fiscal único: a ROC,
designated by the Council of Ministers, of recognised idoneidade, independência and experience in auditing public
entities, for a non-renewable three-year term (no earlier term). -/
def fiscalDesignationValid (isROC byCouncilOfMinisters idoneo independente experiente : Bool) (priorTerms : Nat) : Bool :=
  isROC && byCouncilOfMinisters && idoneo && independente && experiente && decide (priorTerms = 0)

/-- Source: Lei 77/2013 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Term of the fiscal único, in years. -/
def fiscalTermYears : Nat := 3

/-! ## Arts. 21 and 23 — conselho consultivo -/

/-- Source: Lei 77/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Seats per item a)–n). -/
def ccSeats : List (Char × Nat) :=
  [('a', 1), ('b', 1), ('c', 1), ('d', 1), ('e', 1), ('f', 1), ('g', 1), ('h', 1), ('i', 1), ('j', 1),
   ('k', 1), ('l', 1), ('m', 2), ('n', 1)]

/-- Source: Lei 77/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Size of the council by n.º 1. -/
def ccSize : Nat := (ccSeats.map Prod.snd).foldl (· + ·) 0

theorem ccSize_eq : ccSize = 15 := by decide

/-- Source: Lei 77/2013 [corpo] art. 21 n.ºs 2–3 (vigor 1900-01-01). A representative may be designated for a new
three-year term only if he has not already served two successive terms immediately before. -/
def ccDesignationAllowed (successivePriorTerms : Nat) : Bool := decide (successivePriorTerms < 2)

/-- Source: Lei 77/2013 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Term of the representatives, in years. -/
def ccTermYears : Nat := 3

/-- Source: Lei 77/2013 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Convening: by the president, on his own initiative
or at the request of at least three members. -/
def ccConvened (presidentConvenes ownInitiative : Bool) (requesting : Nat) : Bool :=
  presidentConvenes && (ownInitiative || decide (3 ≤ requesting))

/-- Source: Lei 77/2013 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Quorum: at least half of the `N` members. -/
def ccQuorum (N p : Nat) : Prop := N ≤ 2 * p

/-- Source: Lei 77/2013 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Simple majority, reading A: more for than against. -/
def ccPassesPlurality (N p f a : Nat) : Prop := ccQuorum N p ∧ f + a ≤ p ∧ Votes.plurality f a

/-- Source: Lei 77/2013 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Simple majority, reading B: more than half of the
members present. -/
def ccPassesAbsPresent (N p f a : Nat) : Prop := ccQuorum N p ∧ f + a ≤ p ∧ Votes.absPresent p f

instance (N p : Nat) : Decidable (ccQuorum N p) := by unfold ccQuorum; infer_instance
instance (N p f a : Nat) : Decidable (ccPassesPlurality N p f a) := by
  unfold ccPassesPlurality ccQuorum Votes.plurality; infer_instance
instance (N p f a : Nat) : Decidable (ccPassesAbsPresent N p f a) := by
  unfold ccPassesAbsPresent ccQuorum Votes.absPresent; infer_instance

/-- The 15-member council needs 8 present; at that quorum reading A passes with 1 vote, reading B needs 5. -/
theorem cc_readings_min_votes :
    ¬ ccQuorum ccSize 7 ∧ ccQuorum ccSize 8 ∧
    ccPassesPlurality ccSize 8 1 0 ∧ ¬ ccPassesAbsPresent ccSize 8 4 0 ∧ ccPassesAbsPresent ccSize 8 5 0 := by
  decide

/-- Reading B always implies reading A. -/
theorem cc_absPresent_imp_plurality (N p f a : Nat) (h : ccPassesAbsPresent N p f a) :
    ccPassesPlurality N p f a := by
  obtain ⟨hq, hs, hb⟩ := h
  exact ⟨hq, hs, by unfold Votes.absPresent at hb; unfold Votes.plurality; omega⟩

/-! ## Arts. 25 and 27 — directors of the comissões de fiscalização and de disciplina -/

/-- Source: Lei 77/2013 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Renewable five-year term (no renewal limit). -/
def fiscalizacaoDirectorTermYears : Nat := 5

/-- Source: Lei 77/2013 [corpo] art. 27 n.º 2 (vigor 2024-04-01). Renewable five-year term (no renewal limit). -/
def disciplinaDirectorTermYears : Nat := 5

/-- The same calendar day five years earlier. -/
def fiveYearsBefore (t : Date) : Date := ⟨t.y - 5, t.m, t.d⟩

/-- Source: Lei 77/2013 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Also art. 27 n.º 3 (vigor 2024-04-01), same words.
Cooling-off: not currently an auxiliar subject to the CAAJ, and any such activity ended before the date five
years before the designation. -/
def directorCoolingOffOk (currentlyAuxiliar : Bool) (lastAuxiliarEnd : Option Date) (designation : Date) : Bool :=
  !currentlyAuxiliar &&
  match lastAuxiliarEnd with
  | none => true
  | some e => decide (e < fiveYearsBefore designation)

/-- Facts relevant to the cessation of a director. -/
structure CessationFacts where
  termExpired : Bool
  permanentIncapacity : Bool
  supervenientIncompatibility : Bool
  resigned : Bool
  dismissalDeliberatedByBoard : Bool
  dutyBreach : Bool

/-- Source: Lei 77/2013 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Also art. 27 n.º 4 (vigor 2024-04-01). A director
ceases functions on term expiry, permanent incapacity or supervening incompatibility, resignation, or dismissal
deliberated by the board for breach of the duties of office. -/
def directorCeases (c : CessationFacts) : Bool :=
  c.termExpired || c.permanentIncapacity || c.supervenientIncompatibility || c.resigned ||
  (c.dismissalDeliberatedByBoard && c.dutyBreach)

/-- Dismissal without a breach of duties is not a cause of cessation. -/
theorem no_dismissal_without_breach :
    directorCeases ⟨false, false, false, false, true, false⟩ = false := by decide

/-- A collaborator of a disciplinary team. -/
structure TeamMember where
  meritAndAEExperience : Bool
  osaeMember : Bool

/-- Source: Lei 77/2013 [corpo] art. 27 n.º 5 (vigor 2024-04-01). A disciplinary team has three collaborators, one
of them of recognised merit with experience relevant to agentes de execução and not a member of the OSAE. -/
def teamValid (t : List TeamMember) : Bool :=
  t.length == 3 && t.any (fun m => m.meritAndAEExperience && !m.osaeMember)

/-- Term-limit table: board (art. 9) 10 years max, fiscal único (art. 18) 3, council representative (art. 21) 6
successive; commission directors (arts. 25/27) may be renewed any number of times. -/
theorem term_limits :
    2 * boardTermYears = 10 ∧ fiscalTermYears = 3 ∧ 2 * ccTermYears = 6 ∧
    boardDesignationValid true true true true true true 2 = false ∧
    fiscalDesignationValid true true true true true 1 = false ∧
    ccDesignationAllowed 2 = false ∧ ccDesignationAllowed 0 = true := by decide

/-! ## Art. 34 — staff regulation approval -/

inductive ApprovalStatus
  | pending
  | approved
  | refused
  | tacitlyApproved
  deriving DecidableEq, Repr

/-- Source: Lei 77/2013 [corpo] art. 34 n.ºs 2–3 (vigor 1900-01-01). Status, on day `today`, of the staff
regulation / pay statute received by the finance and justice ministers on day `received`: an express decision
within 60 days governs; without one, it is tacitly approved once the 60 days have run. A decision after the
period does not count. Days are `Date.toDays` numbers. -/
def staffRegulationStatus (received today : Nat) (decision : Option (Nat × Bool)) : ApprovalStatus :=
  match decision with
  | some (d, ok) =>
      if d ≤ received + 60 then
        (if d ≤ today then (if ok then .approved else .refused)
         else if today ≤ received + 60 then .pending else .tacitlyApproved)
      else if today ≤ received + 60 then .pending else .tacitlyApproved
  | none => if today ≤ received + 60 then .pending else .tacitlyApproved

/-- A late refusal cannot undo the tacit approval. -/
theorem late_refusal_ineffective (r t d : Nat) (hd : r + 60 < d) (ht : r + 60 < t) :
    staffRegulationStatus r t (some (d, false)) = .tacitlyApproved := by
  have h1 : ¬ d ≤ r + 60 := by omega
  have h2 : ¬ t ≤ r + 60 := by omega
  simp [staffRegulationStatus, h1, h2]

end Law.Acts.Lei_77_2013.P007
