import Law.Common
import Law.Eleicoes.Hondt

/-!
# Lei 5/2008 (DNA profile database): collection, files, insertion, communication, retention and
# destruction of samples; the conselho de fiscalização; regulation and entry into force

## Articles formalized
8 (collection of samples for criminal investigation), 15 (the seven files a)–g)), 18 (insertion),
20 (communication of coincidences), 26 (retention periods), 29 (conselho de fiscalização: three members,
D'Hondt, four-year mandate, oath within 10 days), 34 (destruction of samples), 39 (regulation within six
months of publication), 41 (entry into force 30 days after publication).
Triaged: 30 (organisational).

## Modelling choices and readings
* Times for art. 26 are `Nat` month numbers (1 year = 12 months); hours for the 72-hour validations of
  arts. 18 n.º 6 and 20 n.º 8; day numbers for the 10-day / 30-day periods of arts. 29 and 34.
* Prison terms are in months. Art. 26 n.º 3: "inferior a 5 anos" = `< 60`, "entre 5 e 8 anos" =
  `60 ≤ p ≤ 96` (both ends included, since c) says "superior a 8"), "superior a 8 anos" = `> 96`.
  Alínea d) (+23 years, crimes of CP livro II título I capítulo V) is read as prevailing over a)–c)
  (special rule); the capítulo V membership is a `Bool` input.
* Judgement calls are `Bool` inputs: the judge's weighing under art. 8 n.º 1, "necessária" under art. 8 n.º 7,
  "desnecessária" under art. 18 n.º 3 b), "adequada, necessária e proporcional" under art. 20 n.º 2, the
  urgency conditions of art. 20 n.º 8.
* Art. 18: for parents of missing persons, n.º 1 a) (written consent) and n.º 2 (magistrate's despacho)
  both apply and are read cumulatively. Art. 18 n.º 1 a) names only the volunteers of art. 6 n.º 1; the
  minors / incapable persons of art. 6 n.º 3 (file a) per art. 15 a)) have no insertion rule in art. 18:
  `Insert18.notCovered`. Profiles of convicted persons are inserted by the sentence itself (art. 8 n.os 2–3
  "com a consequente inserção"), and arguido profiles directly by the laboratories (art. 18 n.º 4); both
  are still subject to the chain-of-custody requirement of art. 18 n.º 5.
* Art. 20 n.º 8 (urgent direct communication to the police) is read as a special rule displacing the
  n.º 7 bar on communication before the judicial order is documented.
* Art. 26 n.º 9: the 6-month delay applies when the volunteer did NOT make the art. 6 n.º 4 declaration
  (refusal of crossing for criminal investigation); with the declaration, deletion is immediate.
* Art. 26 n.os 4, 5, 7: the new elimination date after a new conviction / an art. 128 CP extinction, and
  the maximum criminal prescription period, are parameters (outside this text).
* Art. 41: "30 dias após a publicação" is read as publication day + 30 (`Date.addDays`); art. 39 "seis meses
  após a publicação" as the same day number six months later. Publication date 2008-02-12 is from the DB
  header of the act.

## Theorems
* `ret26e_monotone`, `ret26e_cliff_5y`, `ret26e_cliff_8y`, `ret26e_capV_ge`: the convicted-persons retention
  of art. 26 n.º 3 is monotone in the sentence but jumps by 2 years (+ the month) at 5 years and by 3 years at
  8 years; the capítulo V rule is never shorter.
* `sentence_order_iff_transfer`: art. 8 n.º 2 (sample always ordered in the sentence) and art. 26 n.º 8
  (transfer from file g) to file e)) use the same test.
* `g_file_requires_applicable_3y`: an arguido profile from a process whose applicable penalty is below
  3 years has no file under art. 15 g) (note: art. 8 n.º 1 itself sets no threshold).
* `parent_needs_both`: art. 18 insertion of a parent's profile needs consent and despacho.
* `fiscalizacao_three_members`: D'Hondt over any non-empty set of groups gives exactly three members.
* `entry_into_force_date`, `regulation_deadline`: 2008-03-13 and 2008-08-12.
* FINDING `destroy34_no_term_d_f`: art. 34 n.º 2 sends the samples of the "restantes ficheiros" to "os
  prazos previstos no n.º 1 do artigo 26.º", but art. 26 n.º 1 sets terms only for files a), b), c). The
  samples of file d) ('amostras problema' for criminal investigation) and of file f) (professionals) — which
  art. 34 n.º 1 does not destroy immediately — have no destruction term (their profiles' terms are in
  art. 26 n.os 2 and 6, which art. 34 does not cite).

## Notes (not findings)
* Art. 8 n.os 5, 6, 8 (CPP art. 171; information document "sempre que possível"; costs as process charges)
  are recorded as inputs / left out; they contain nothing to compute.
* Art. 26 n.º 4 triggers an update on any new "medida de segurança", while art. 8 n.º 3 orders collection
  only for internment under CP art. 91 n.º 2; harmless (n.º 4 only updates an existing record).
* Art. 15 n.os 2–3 (separation of files, ban on nominal search) and art. 29 n.os 1–3, 5 (nature,
  incompatibility, publication) are organisational and not modelled.
-/

namespace Law.Acts.Lei_5_2008.P007

open Law

/-! ## Art. 8 — collection of samples for criminal investigation -/

/-- Inputs for a collection of a sample from an arguido. -/
structure Arguido8 where
  requested : Bool          -- a pedido do arguido
  consents : Bool           -- com consentimento do arguido
  judgeOrdered : Bool       -- despacho do juiz (oficioso ou a requerimento escrito)
  judgeWeighed : Bool       -- o juiz ponderou a necessidade (integridade pessoal, intimidade)
  deriving Repr

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 1 (vigor 2017-08-27). Collection from an arguido in a pending process
(for the art. 19.º-A interconnection) is lawful at his request, with his consent, or by a judge's order after
weighing necessity. -/
def lawfulPending (a : Arguido8) : Bool :=
  a.requested || a.consents || (a.judgeOrdered && a.judgeWeighed)

/-- Facts of the conviction relevant to art. 8 n.os 2–3. -/
structure Sentence8 where
  doloso : Bool
  penaConcretaMonths : Nat      -- concrete prison term (even if substituted)
  inimputavel : Bool
  internamento91n2 : Bool       -- medida de segurança de internamento, CP art. 91 n.º 2 (even if suspended)
  deriving Repr

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 2 (vigor 2017-08-27). Conviction for an intentional crime with a
concrete prison term ≥ 3 years (even if substituted): collection and insertion always ordered in the sentence. -/
def mustOrderN2 (s : Sentence8) : Bool := s.doloso && decide (36 ≤ s.penaConcretaMonths)

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 3 (vigor 2017-08-27). Inimputável with internment under CP art. 91
n.º 2 (even if suspended under art. 98): collection always ordered in the sentence. -/
def mustOrderN3 (s : Sentence8) : Bool := s.inimputavel && s.internamento91n2

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 2 (vigor 2017-08-27). Either n.º 2 or n.º 3 forces the order. -/
def mustOrderInSentence (s : Sentence8) : Bool := mustOrderN2 s || mustOrderN3 s

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 4 (vigor 2017-08-27). On refusal of an ordered collection the
judge may compel it under CPP art. 172 (a power, not a duty). -/
def mayCompel (ordered refused : Bool) : Bool := ordered && refused

/-- Source: Lei 5/2008 [corpo] art. 8 n.º 7 (vigor 2017-08-27). Arguido in several processes: a new collection
takes place only if no profile is kept in file g) or the judicial authority deems a new sample necessary. -/
def newCollection (profileInG authorityDeemsNecessary : Bool) : Bool :=
  !profileInG || authorityDeemsNecessary

/-! ## Art. 15 — the files of the database -/

inductive File | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Where a sample comes from. -/
inductive Origin
  | volunteer6n1 | volunteer6n3 | problemaCivil7n1 | referenciaDesaparecido7n1 | parente7n2
  | problemaCrime8n5 | condenado8n2 | inimputavel8n3 | profissional | arguido8n1
  deriving DecidableEq, Repr

/-- Source: Lei 5/2008 [corpo] art. 15 n.º 1 a)–g) (vigor 2017-08-27). File receiving a profile:
convicted persons only after the decision becomes final (e)); arguidos only in processes with an applicable
penalty ≥ 3 years of prison (g)); `none` otherwise. -/
def fileOf (o : Origin) (applicableMaxMonths : Nat) (transitado : Bool) : Option File :=
  match o with
  | .volunteer6n1 | .volunteer6n3 => some .a
  | .problemaCivil7n1 => some .b
  | .referenciaDesaparecido7n1 | .parente7n2 => some .c
  | .problemaCrime8n5 => some .d
  | .condenado8n2 | .inimputavel8n3 => if transitado then some .e else none
  | .profissional => some .f
  | .arguido8n1 => if 36 ≤ applicableMaxMonths then some .g else none

theorem g_file_requires_applicable_3y (m : Nat) (t : Bool) (h : m < 36) :
    fileOf .arguido8n1 m t = none := by
  simp [fileOf]; omega

/-! ## Art. 18 — insertion -/

inductive Insert18 | yes | no | notCovered
  deriving DecidableEq, Repr

/-- Inputs for insertion. -/
structure Ins18 where
  writtenConsent : Bool             -- n.º 1, given at collection
  magistrateDespacho : Bool         -- n.º 2
  identifiedByDirectComparison : Bool  -- n.º 3 a)
  magistrateDeemsUnnecessary : Bool -- n.º 3 b)
  chainOfCustody : Bool             -- n.º 5
  deriving Repr

/-- Source: Lei 5/2008 [corpo] art. 18 n.os 1–5 (vigor 2017-08-27). Insertion of a profile: consent for
volunteers (art. 6 n.º 1), parents and professionals; despacho for reference samples of missing persons and
their parents; 'amostras problema' inserted unless identified by direct comparison or deemed unnecessary;
convicted and arguido profiles per art. 8 / n.º 4; the chain of custody is always required. -/
def insert18 (o : Origin) (i : Ins18) : Insert18 :=
  let ok := fun (c : Bool) => if i.chainOfCustody && c then Insert18.yes else Insert18.no
  match o with
  | .volunteer6n1 | .profissional => ok i.writtenConsent
  | .parente7n2 => ok (i.writtenConsent && i.magistrateDespacho)
  | .referenciaDesaparecido7n1 => ok i.magistrateDespacho
  | .problemaCivil7n1 | .problemaCrime8n5 =>
      ok (!i.identifiedByDirectComparison && !i.magistrateDeemsUnnecessary)
  | .condenado8n2 | .inimputavel8n3 | .arguido8n1 => ok true
  | .volunteer6n3 => .notCovered

theorem parent_needs_both (i : Ins18) :
    insert18 .parente7n2 i = .yes ↔ (i.chainOfCustody ∧ i.writtenConsent ∧ i.magistrateDespacho) := by
  cases h1 : i.chainOfCustody <;> cases h2 : i.writtenConsent <;> cases h3 : i.magistrateDespacho <;>
    simp [insert18, h1, h2, h3]

/-- Source: Lei 5/2008 [corpo] art. 18 n.º 6 (vigor 2017-08-27). Insertion of an 'amostra problema' must be
communicated to the judicial authority for validation within 72 hours (hour numbers). -/
def validationDue18 (insertedAtHour : Nat) : Nat := insertedAtHour + 72

def validInTime18 (insertedAtHour communicatedAtHour : Nat) : Bool :=
  decide (communicatedAtHour ≤ validationDue18 insertedAtHour)

/-! ## Art. 20 — communication of data -/

/-- Inputs for communicating the personal data behind a coincidence. -/
structure Comm20 where
  judgeDecidedProportional : Bool   -- n.º 2 despacho fundamentado
  processIdentified : Bool          -- n.º 7
  orderDocumented : Bool            -- n.º 7
  seriousCrime : Bool               -- n.º 8 terrorismo, criminalidade violenta ou altamente organizada
  urgent : Bool                     -- n.º 8 urgente a identificação de suspeitos
  authoritiesUnreachable : Bool     -- n.º 8 não sendo possível recorrer às autoridades judiciárias
  deriving Repr

/-- Source: Lei 5/2008 [corpo] art. 20 n.º 8 (vigor 2017-08-27). Urgent path: direct communication to the
criminal police bodies. -/
def urgentPath (c : Comm20) : Bool := c.seriousCrime && c.urgent && c.authoritiesUnreachable

/-- Source: Lei 5/2008 [corpo] art. 20 n.º 2 (vigor 2017-08-27). Personal data and expert report of a
coincident profile go to the process only on a judge's despacho finding it adequate, necessary and
proportional, the process being identified and the order documented (n.º 7), or via the urgent path (n.º 8). -/
def mayCommunicatePersonalData (c : Comm20) : Bool :=
  (c.judgeDecidedProportional && c.processIdentified && c.orderDocumented) || urgentPath c

/-- Source: Lei 5/2008 [corpo] art. 20 n.º 8 (vigor 2017-08-27). After an urgent direct communication, the
step must be submitted for validation by the judge within 72 hours. -/
def validationDue20 (communicatedAtHour : Nat) : Nat := communicatedAtHour + 72

/-- Source: Lei 5/2008 [corpo] art. 20 n.º 6 (vigor 2017-08-27). Communication to other entities for the
purposes of art. 23 needs the favourable opinion of both the conselho de fiscalização and the CNPD. -/
def mayCommunicateArt23 (cfFavourable cnpdFavourable : Bool) : Bool := cfFavourable && cnpdFavourable

/-- Source: Lei 5/2008 [corpo] art. 20 n.º 3 (vigor 2017-08-27). The expert report includes the data
subject's profile only when the judicial authority so determines. -/
def reportIncludesProfile (authorityDetermined : Bool) : Bool := authorityDetermined

/-! ## Art. 26 — retention (months) -/

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 3 a)–e) (vigor 2017-08-27). Extra months over the sentence /
security measure: +5 y (< 5 y), +7 y (5–8 y), +10 y (> 8 y), +23 y for crimes of CP livro II título I
capítulo V (prevailing). -/
def extra26 (durationMonths : Nat) (capV : Bool) : Nat :=
  if capV then 276
  else if durationMonths < 60 then 60
  else if durationMonths ≤ 96 then 84
  else 120

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 3 (vigor 2017-08-27). File e): elimination month = insertion +
concrete sentence (or security measure) + extra. -/
def elimination26e (insertedAt durationMonths : Nat) (capV : Bool) : Nat :=
  insertedAt + durationMonths + extra26 durationMonths capV

/-- Total retention period of file e) (months after insertion). -/
def ret26e (p : Nat) (capV : Bool) : Nat := p + extra26 p capV

theorem ret26e_monotone (p q : Nat) (b : Bool) (h : p ≤ q) : ret26e p b ≤ ret26e q b := by
  unfold ret26e extra26
  cases b
  · simp only [Bool.false_eq_true, if_false]
    by_cases h1 : p < 60 <;> by_cases h2 : p ≤ 96 <;> by_cases h3 : q < 60 <;> by_cases h4 : q ≤ 96 <;>
      simp only [h1, h2, h3, h4, if_true, if_false] <;> omega
  · simp only [if_true]; omega

theorem ret26e_cliff_5y : ret26e 59 false = 119 ∧ ret26e 60 false = 144 := by decide

theorem ret26e_cliff_8y : ret26e 96 false = 180 ∧ ret26e 97 false = 217 := by decide

theorem ret26e_capV_ge (p : Nat) : ret26e p false ≤ ret26e p true := by
  simp [ret26e, extra26]; split <;> (try split) <;> omega

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 4 (vigor 2017-08-27). A new conviction (security measure, or
intentional crime with concrete prison ≥ 3 y, even substituted) updates the elimination date only after it
becomes final. `newDate` is the recomputed date (parameter). -/
def updateOnNewConviction (current newDate : Nat) (securityMeasure doloso : Bool) (penaMonths : Nat)
    (transitado : Bool) : Nat :=
  if transitado && (securityMeasure || (doloso && decide (36 ≤ penaMonths))) then newDate else current

/-- Retention outcome of a profile. -/
inductive Ret26
  | unlimited                    -- kept
  | deleteAt (month : Nat)       -- eliminated at that month
  | deleteByDespacho             -- eliminated by magistrate's despacho
  | transferTo (file : File)
  deriving DecidableEq, Repr

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 1 a) (vigor 2017-08-27) and n.º 9. Volunteers (file a)): unlimited
unless consent revoked in writing; deletion immediate, or 6 months after the request when the volunteer did
not make the art. 6 n.º 4 declaration. -/
def ret26a (revokedAt : Option Nat) (madeDeclaration6n4 : Bool) : Ret26 :=
  match revokedAt with
  | none => .unlimited
  | some t => .deleteAt (if madeDeclaration6n4 then t else t + 6)

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 1 b) (vigor 2017-08-27). File b): unlimited until identification,
then deleted by the magistrate's despacho. -/
def ret26b (identified : Bool) : Ret26 := if identified then .deleteByDespacho else .unlimited

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 1 c) (vigor 2017-08-27). File c): until identification (despacho)
or until a parent requests deletion of his own profile in writing. -/
def ret26c (identified : Bool) (parentRequestedAt : Option Nat) : Ret26 :=
  if identified then .deleteByDespacho
  else match parentRequestedAt with
    | some t => .deleteAt t
    | none => .unlimited

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 2 a)–b) (vigor 2017-08-27). File d): transferred to file g) if the
sample is identified with the arguido; otherwise deleted 20 years after insertion. -/
def ret26d (insertedAt : Nat) (identifiedWithArguido : Bool) : Ret26 :=
  if identifiedWithArguido then .transferTo .g else .deleteAt (insertedAt + 240)

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 6 (vigor 2017-08-27). File f): deleted 20 years after the
professional ceases functions. -/
def ret26f (ceasedAt : Nat) : Ret26 := .deleteAt (ceasedAt + 240)

/-- Source: Lei 5/2008 [corpo] art. 26 n.º 7 (vigor 2017-08-27) and n.º 8. File g): at the end of the process
by despacho (or transfer to file e) when it ends in a final conviction for an intentional crime with prison
≥ 3 y), else ex officio at the end of the maximum prescription period (`prescriptionEnd`, parameter). -/
def ret26g (processEnded convictedDoloso : Bool) (penaMonths prescriptionEnd : Nat) : Ret26 :=
  if processEnded then
    (if convictedDoloso && decide (36 ≤ penaMonths) then .transferTo .e else .deleteByDespacho)
  else .deleteAt prescriptionEnd

theorem sentence_order_iff_transfer (s : Sentence8) :
    mustOrderN2 s = true ↔ ret26g true s.doloso s.penaConcretaMonths 0 = .transferTo .e := by
  cases h : s.doloso <;> simp [mustOrderN2, ret26g, h]

/-! ## Art. 29 — conselho de fiscalização -/

/-- Source: Lei 5/2008 [corpo] art. 29 n.os 3–4 (vigor 1900-01-01). Three members designated by the
Assembleia da República by the D'Hondt highest-average method: members per group, from the group sizes `v`
of `n` groups. -/
def membersPerGroup (v : Nat → Nat) (n : Nat) : Nat → Nat := Law.Eleicoes.Hondt.hondt v n 3

/-- Source: Lei 5/2008 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Mandate of four years (in years). -/
def mandateYears : Nat := 4

/-- Source: Lei 5/2008 [corpo] art. 29 n.º 6 (vigor 1900-01-01). Oath before the AR within the 10 days
following publication of the list (day numbers). -/
def oathInTime (listPublishedDay oathDay : Nat) : Bool :=
  decide (listPublishedDay < oathDay ∧ oathDay ≤ listPublishedDay + 10)

theorem fiscalizacao_three_members (v : Nat → Nat) (n : Nat) (hn : 0 < n) :
    Law.Eleicoes.Hondt.sumTo (membersPerGroup v n) n = 3 :=
  Law.Eleicoes.Hondt.hondt_sum v hn 3

/-! ## Art. 34 — destruction of samples -/

inductive Destroy34
  | immediatelyAfterProfile
  | asArt26n1 (file : File)   -- the term art. 26 n.º 1 sets for that file
  | noTerm
  deriving DecidableEq, Repr

/-- Source: Lei 5/2008 [corpo] art. 34 n.os 1–2 (vigor 2017-08-27). Samples of volunteers (art. 6 n.º 1),
convicted persons (art. 8 n.os 2–3) and pending arguidos (art. 8 n.º 1) are destroyed right after the profile
is obtained; samples of the other files "nos prazos previstos no n.º 1 do artigo 26.º", which exist only for
files a), b), c). -/
def destroy34 (o : Origin) : Destroy34 :=
  match o with
  | .volunteer6n1 | .condenado8n2 | .inimputavel8n3 | .arguido8n1 => .immediatelyAfterProfile
  | .volunteer6n3 => .asArt26n1 .a
  | .problemaCivil7n1 => .asArt26n1 .b
  | .referenciaDesaparecido7n1 | .parente7n2 => .asArt26n1 .c
  | .problemaCrime8n5 | .profissional => .noTerm

/-- Source: Lei 5/2008 [corpo] art. 34 n.º 2 (vigor 2017-08-27). The sample behind a profile transferred
under art. 26 n.º 8 is destroyed immediately once the arguido's whereabouts are known. -/
def destroyTransferredNow (transferredN8 whereaboutsKnown : Bool) : Bool := transferredN8 && whereaboutsKnown

/-- Source: Lei 5/2008 [corpo] art. 34 n.º 4 (vigor 2017-08-27). After notice by the conselho de fiscalização,
INMLCF / LPC must destroy the samples within 30 days (day numbers). -/
def destructionDue34 (notifiedDay : Nat) : Nat := notifiedDay + 30

/-- FINDING: crime-scene samples (file d)) and professionals' samples (file f)) get no destruction term. -/
theorem destroy34_no_term_d_f :
    destroy34 .problemaCrime8n5 = .noTerm ∧ destroy34 .profissional = .noTerm ∧
    fileOf .problemaCrime8n5 0 false = some .d ∧ fileOf .profissional 0 false = some .f := by decide

/-! ## Arts. 39 and 41 — regulation and entry into force -/

/-- Publication of Lei 5/2008 (Diário da República n.º 30/2008, Série I, 2008-02-12). -/
def publication : Date := ⟨2008, 2, 12⟩

/-- Source: Lei 5/2008 [corpo] art. 41 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: Lei 5/2008 [corpo] art. 39 (vigor 1900-01-01). The operating regulation of the database is
approved by the conselho médico-legal of the INML within six months of publication (same day number,
six months later). -/
def regulationDeadline : Date := ⟨publication.y, publication.m + 6, publication.d⟩

theorem entry_into_force_date : entryIntoForce = ⟨2008, 3, 13⟩ := by
  unfold entryIntoForce publication; decide

theorem regulation_deadline : regulationDeadline = ⟨2008, 8, 12⟩ ∧ regulationDeadline.valid = true := by
  decide

end Law.Acts.Lei_5_2008.P007
