import Law.Common

/-!
# DL 376/84 — Regulamento sobre a Fiscalização de Produtos Explosivos, arts. 9, 26, 27, 29

Articles formalized (all `[decreto]` context, i.e. the Regulamento annexed to DL 376/84):
* art. 9 (Competência da PSP): the decidable parts — d) import/export licences require a prior
  favourable report of the Comissão dos Explosivos (CE); e) acquisition/use licences for cloratos only
  when not for pharmaceutical purposes; i) firework/bomb licences valid for at most one year.
  The remaining paragraphs (a, b, c, f, g, h, j) are pure competence/cooperation clauses with no
  decidable condition and are listed, not modelled.
* art. 26 (Sanções): the menu of sanctions (coima + accessory sanctions of arts. 20, 28, 29),
  the dismissal condition of n.º 2, and n.º 3 (attempt and negligence are punishable).
* art. 27 (Coimas): the frame 4500$00–450000$00 (kept in escudos, as in the text; no euro
  conversion is stated in the DB text) and the competent authority of n.º 2.
* art. 29 (Suspensão temporária): the four grounds of n.º 1 and the repetition rule of n.º 2.

Modelling choices / readings:
* The DB holds several articles numbered 19, 20 and 28 in the `[decreto]` context. Cross-references
  were resolved by content (read with `tools/show_article.py` this session): art. 26 n.º 1 cites
  arts. 20 (Apreensão de objectos e produtos), 28 (Encerramento do estabelecimento) and 29;
  art. 27 n.º 2 cites art. 19 n.os 4 e 5 (Autos de notícia), whose n.º 4 sends autos raised by CE
  (and other technical directorates') staff to the CE and n.º 5 sends the others to the PSP
  Comando-Geral, except autos about a sinistro, which go to the CE.
* Art. 27 n.º 2 says «consoante os casos previstos nos n.os 4 e 5» without saying whether the
  exception of n.º 5 (sinistro → CE) carries the coima competence with it. Two readings are
  modelled (`authorityByDestination`, `authorityByRaiser`) and `art27_readings_differ` shows they
  differ exactly on sinistro autos raised by non-CE entities. Note only: the article says
  «consoante», not «respectivamente», and either reading yields a competent authority.
* «Repetição» (art. 29 n.º 2): a second, identical infraction committed on or after the punishment
  date and strictly before its first anniversary. The anniversary is the same day/month one year
  later (a 29 February punishment gives a key of yyyy+1-02-29, which still compares correctly with
  every real date of that year).
* Judgment calls («faltas graves», «incapacidade técnica», «idoneidade», «gravidade», «identical»
  infraction) are Bool inputs.

Findings: none.
Left out: graduation of the coima within the frame (no criteria in these articles).
-/

namespace Law.Acts.DL_376_1984.P014

open Law

/-! ## Art. 9 — PSP competences -/

/-- Source: DL 376/1984 [decreto] art. 9 d) (vigor 1988-12-27). PSP may grant an import/export licence for explosives or cloratos only after a favourable CE report. -/
def mayGrantImportExportLicence (ceReportFavourable : Bool) : Bool := ceReportFavourable

/-- Source: DL 376/1984 [decreto] art. 9 e) (vigor 1988-12-27). PSP acquisition licences cover cloratos only when not destined for pharmaceutical purposes (explosives and black powder always). -/
inductive Art9eProduct | explosive | blackPowder | clorato
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 9 e) (vigor 1988-12-27). Whether the PSP acquisition/use licence regime of e) applies to the product. -/
def art9eApplies : Art9eProduct → (pharmaceutical : Bool) → Bool
  | .explosive, _ => true
  | .blackPowder, _ => true
  | .clorato, pharma => !pharma

/-- Source: DL 376/1984 [decreto] art. 9 i) (vigor 1988-12-27). Maximum validity of a licence for bombs de arremesso / fireworks: one year. -/
def fireworkLicenceMaxYears : Nat := 1

/-- Source: DL 376/1984 [decreto] art. 9 i) (vigor 1988-12-27). A firework licence issued on `issue` and expiring on `expiry` is lawful only if it does not run past one year from issue. -/
def fireworkLicenceValidityOk (issue expiry : Date) : Bool :=
  decide (issue ≤ expiry) &&
    decide (expiry.key ≤ (issue.y + fireworkLicenceMaxYears) * 10000 + issue.m * 100 + issue.d)

theorem fireworkLicence_two_years_rejected (d : Date) :
    fireworkLicenceValidityOk d ⟨d.y + 2, d.m, d.d⟩ = false := by
  simp only [fireworkLicenceValidityOk, fireworkLicenceMaxYears, Date.key, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  right; omega

/-! ## Art. 26 — sanctions -/

/-- Source: DL 376/1984 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Sanctions available: the coima (always) and, by gravity, the accessory sanctions of arts. 20 (seizure), 28 (closure) and 29 (suspension). -/
inductive Sanction | coima | seizureArt20 | closureArt28 | suspensionArt29
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The coima is mandatory; accessory sanctions depend on gravity (`graveEnough`) and on their own article's conditions (`ownConditions`). -/
def sanctionAvailable (s : Sanction) (graveEnough ownConditions : Bool) : Bool :=
  match s with
  | .coima => true
  | _ => graveEnough && ownConditions

/-- Source: DL 376/1984 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Attempt and negligence are punishable; so the culpability form never excludes punishment. -/
inductive Form | consummatedIntent | attempt | negligence
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Whether a contra-ordenação in the given form is punishable. -/
def punishable : Form → Bool
  | _ => true

/-- Source: DL 376/1984 [decreto] art. 26 n.º 2 (vigor 1900-01-01). A responsible technician, works foreman or administrative director may be dismissed only if found culpable of serious faults and those facts show technical incapacity or lack of idoneidade. -/
def mayBeDismissed (culpableOfSeriousFaults technicalIncapacity lacksIdoneidade : Bool) : Bool :=
  culpableOfSeriousFaults && (technicalIncapacity || lacksIdoneidade)

theorem dismissal_needs_serious_fault (a b : Bool) : mayBeDismissed false a b = false := by
  simp [mayBeDismissed]

/-! ## Art. 27 — coimas -/

/-- Source: DL 376/1984 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Minimum coima, in escudos: 4500$00. -/
def coimaMinEsc : Int := 4500

/-- Source: DL 376/1984 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Maximum coima, in escudos: 450000$00. -/
def coimaMaxEsc : Int := 450000

/-- Source: DL 376/1984 [decreto] art. 27 n.º 1 (vigor 1900-01-01). A coima amount (escudos) is within the legal frame. -/
def coimaInFrame (x : Int) : Bool := decide (coimaMinEsc ≤ x) && decide (x ≤ coimaMaxEsc)

theorem coima_max_is_100x_min : coimaMaxEsc = 100 * coimaMinEsc := by decide

/-- Who raised the auto de notícia (art. 19 n.os 4–5 of the Regulamento). -/
inductive Raiser
  /-- CE, Direcção-Geral de Geologia e Minas, DGE energy/fuel departments, DG Transportes Terrestres / Viação (n.º 4). -/
  | technical
  /-- the remaining entities of art. 3 (n.º 5). -/
  | other
  deriving DecidableEq, Repr

inductive Authority | psCommanderGeneral | cePresident
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Autos raised by technical staff go to the CE. Source: DL 376/1984 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Others go to the PSP Comando-Geral, except those about a sinistro, which go to the CE. -/
def autoDestination : Raiser → (sinistro : Bool) → Authority
  | .technical, _ => .cePresident
  | .other, true => .cePresident
  | .other, false => .psCommanderGeneral

/-- Source: DL 376/1984 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Reading A: coima competence follows where the auto is sent under art. 19 n.os 4–5 (sinistro exception included). -/
def authorityByDestination (r : Raiser) (sinistro : Bool) : Authority := autoDestination r sinistro

/-- Source: DL 376/1984 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Reading B: n.º 4 cases → CE president, n.º 5 cases → PSP commander-general, ignoring the sinistro exception. -/
def authorityByRaiser : Raiser → (sinistro : Bool) → Authority
  | .technical, _ => .cePresident
  | .other, _ => .psCommanderGeneral

/-- The two readings of art. 27 n.º 2 differ exactly on sinistro autos raised by non-technical entities. -/
theorem art27_readings_differ (r : Raiser) (s : Bool) :
    authorityByDestination r s ≠ authorityByRaiser r s ↔ (r = .other ∧ s = true) := by
  cases r <;> cases s <;> decide

/-! ## Art. 29 — temporary suspension -/

/-- Source: DL 376/1984 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Repetition: after being punished on `punished` for an infraction, the licensee commits an identical one on `committed`, before 1 year from the punishment has elapsed. -/
def isRepetition (identical : Bool) (punished committed : Date) : Bool :=
  identical && decide (punished ≤ committed) &&
    decide (committed.key < (punished.y + 1) * 10000 + punished.m * 100 + punished.d)

/-- Source: DL 376/1984 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Grounds for total or partial temporary suspension of an establishment. -/
structure Art29Facts where
  /-- a) does not pay the coima imposed -/
  coimaUnpaid : Bool
  /-- b) unauthorised changes to installations or manufacture -/
  unauthorisedChanges : Bool
  /-- c) no responsible technician where regulations require one -/
  technicianRequired : Bool
  hasTechnician : Bool
  /-- d) repetition of infraction (n.º 2) -/
  repetition : Bool

/-- Source: DL 376/1984 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Suspension «terá lugar» when any ground a)–d) holds. -/
def suspensionDue (f : Art29Facts) : Bool :=
  f.coimaUnpaid || f.unauthorisedChanges || (f.technicianRequired && !f.hasTechnician) || f.repetition

/-- An offence on the first anniversary of the punishment is no longer a repetition. -/
theorem anniversary_not_repetition (p : Date) :
    isRepetition true p ⟨p.y + 1, p.m, p.d⟩ = false := by
  simp [isRepetition, Date.key]

/-- A non-identical offence never counts as repetition, however close in time. -/
theorem nonidentical_not_repetition (p c : Date) : isRepetition false p c = false := by
  simp [isRepetition]

example : isRepetition true ⟨2024, 3, 10⟩ ⟨2025, 3, 9⟩ = true := by decide
example : isRepetition true ⟨2024, 3, 10⟩ ⟨2024, 3, 9⟩ = false := by decide

/-- Missing technician is a ground only when regulations require one. -/
theorem no_technician_not_ground_if_not_required (h : Bool) :
    suspensionDue ⟨false, false, false, h, false⟩ = false := by
  cases h <;> rfl

end Law.Acts.DL_376_1984.P014
