import Law.Common

/-!
# Lei 81/2021 (antidopagem), part 2: communication and publication of sanctions, transitional rules, entry into force,
# and the annex II rules on what is doping, how it is proved and the prohibited list / TUE

## Articles formalized
Decree: 90 (communication of sanctions, registry, publication, confidentiality), 94 (transitional rule), 102 (entry
into force). Annex II: 1 (definition of doping), 2 (the eleven anti-doping rule violations 2.1 to 2.11), 3 (burden and
standard of proof, presumptions, deviations), 4 (prohibited list, specific and recreational substances, criteria for
listing, therapeutic use exemptions, monitoring programme).

## Modelling choices and readings
* Dates use `Law.Date`. A period of n days is nominal: the last day is trigger + n (`Date.addDays`), the trigger day
  is not counted. "Decorrido o prazo" (art. 90 n.º 1) is read as strictly after the last day of the period.
* Months are added with the day clamped to the end of a shorter month (`addMonths`); the statute does not say.
* Art. 90 n.º 2: a suspension is "being served" on day t when start <= t <= last day (both inclusive); the list is
  independent of the sport (`lista_ignora_modalidade`).
* Art. 90 n.º 4 regulates the phase after notification and communication to the NADO, the federation and WADA; the
  function only decides the permissions within that phase.
* Art. 90 n.º 6 gives 20 days without a starting point; it is read as the same trigger as n.º 5 (the date of the final
  decision on appeal).
* Art. 90 n.º 8: the 10 years end on the anniversary of reception (inclusive).
* Art. 90 n.º 13: "estrangeiro, com licença desportiva estrangeira ou com residência oficial no estrangeiro" is read as
  alternatives.
* Annex 2.3: "sem justificação válida" is attached grammatically to "falta" only; `viol23` is that literal reading and
  `viol23_all` the reading in which the justification excuses all four conducts. `leituras23_diferem` gives the
  exact difference.
* Annex 2.4: the 12 months start at the first of the three failures and end the day before its anniversary
  (strictly less than one year later); any failure may be the first. "Tal como definido na Norma Internacional" is
  not reproduced, so missed tests and filing failures are not distinguished.
* Annex 2.1.3: for substances with a decision limit the statute only says that the "any quantity" rule does not
  apply (and 2.1.4 allows special reporting criteria); `presenca` takes "the criterion of the list is met" as an input.
* Annex 2.6, 2.8: "em competição" / "fora de competição" use the classification of 4.2.1 (`Proibicao`): a substance
  prohibited out of competition is prohibited at all times.
* Annex 2.10.2 and 2.10.1: "e/ou" in the athlete's defence is read as either ground being enough.
* Annex 2.11: the last sentence ("incluem") is read as extending retaliation to acts without good-faith basis or
  disproportionate, not as an exclusive definition.
* Annex 3.1: the standards of proof are an ordered scale (`Padrao`), not numbers.
* Annex 3.2.5: refusing to "comparecer e responder" is read as refusing either; the panel "pode", so the function only
  says whether the inference is open.
* Annex 4.4.3.1 and 4.4.3.2: the text leaves some cases without a rule (what happens to the national TUE if WADA finds
  that the IF was right and the NADO then says nothing; what the international TUE is worth during the 21 days).
  `tueNacional` and `tueInternacional` fill them as: no NADO decision means national and out-of-competition validity
  stay; before the 21 days run out an IF TUE is valid internationally and out of competition only.
* Facts the statute leaves to judgment (good faith, reasonable time, scientific validity) are `Bool` inputs.

## Findings
None. See the remarks below.

## Remarks that are not findings
* `confidencialidade_sem_fim` (decisions of minors, protected and recreational athletes are never mandatorily published): art. 90 n.º 15 ends the confidentiality duty of the notified bodies with ADoP's public
  disclosure, but n.º 10 and n.º 12 mean there are decisions that are never required to be disclosed (acquittals,
  minors, protected and recreational athletes); for those the duty has no fixed end.
* `cada_infracao_tem_agente`: the annex lets 2.1 to 2.4 be committed only by the athlete.
* `posse_fora_competicao_so_competicao`: out of competition, possession of a substance prohibited only in competition is
  not a violation of 2.6.1.

## Left out
Art. 90 n.º 3 (animals) and n.º 14 are encoded only as presence/language conditions. The annex 2.1.1 (no need to show
intent), 2.2.1, 2.7 and 2.9 are Bool predicates because the statute gives no further condition. Art. 4.2.4 (WADA
Executive Committee decides on new classes) and 4.4.4.1 (process for the event TUE) are organisational and are
folded into the docstrings of 4.2.2 and 4.4.4. The footnote numbers in the DRE text are ignored.
-/

namespace Law.Acts.Lei_81_2021.P002

open Law

/-- Add `n` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `n` years (same day and month). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-! ## Article 102: entry into force -/

/-- Publication date of the law in the Diário da República (Série I, 2021-11-30). -/
def publication : Date := ⟨2021, 11, 30⟩

/-- Source: Lei 81/2021 [decreto] art. 102 (vigor 1900-01-01). The law enters into force 15 days after publication (nominal count). -/
def entryIntoForce (pub : Date) : Date := pub.addDays 15

theorem entry_2021 : entryIntoForce publication = ⟨2021, 12, 15⟩ := by decide +kernel

/-! ## Article 94: transitional rule -/

/-- Source: Lei 81/2021 [decreto] art. 94 n.º 1 (vigor 1900-01-01). Last day to adapt federation and professional league regulations: 120 days after entry into force. -/
def adaptationDeadline (entry : Date) : Date := entry.addDays 120

/-- Source: Lei 81/2021 [decreto] art. 94 n.º 1 (vigor 1900-01-01). A regulation adopted on `adopted` is in time iff that day is not after the deadline. -/
def adaptedInTime (entry adopted : Date) : Bool := decide (adopted ≤ adaptationDeadline entry)

/-- Source: Lei 81/2021 [decreto] art. 94 n.º 2 (vigor 1900-01-01). The adapted regulation counts only once registered at ADoP (the text sets no deadline for the registration). -/
def regulationCompliant (entry adopted : Date) (registeredAtAdoP : Bool) : Bool :=
  adaptedInTime entry adopted && registeredAtAdoP

theorem deadline_2022 : adaptationDeadline (entryIntoForce publication) = ⟨2022, 4, 14⟩ := by decide +kernel

theorem unregistered_never_compliant (entry adopted : Date) :
    regulationCompliant entry adopted false = false := by
  simp [regulationCompliant]

/-! ## Article 90: communication, registry and publication of sanctions -/

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 1 (vigor 1900-01-01). A disciplinary decision is notified to ADoP and the federation only after the impugnation period (last day `periodEnd`) has run out. -/
def notifiedAfterPeriod (periodEnd : Date) (toAdop toFederation : Option Date) : Bool :=
  match toAdop, toFederation with
  | some a, some f => decide (periodEnd < a) && decide (periodEnd < f)
  | _, _ => false

/-- A suspension imposed on an athlete in some sport, from `start` to `last` (both inclusive). -/
structure Suspension where
  athlete : Nat
  sport : Nat
  start : Date
  last : Date

/-- Is the suspension being served on day `t`? -/
def servingOn (t : Date) (s : Suspension) : Bool := decide (s.start ≤ t) && decide (t ≤ s.last)

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 2 (vigor 1900-01-01). The list ADoP sends to all federations: athletes serving an art. 87 suspension on the first day of the season, whatever the sport. -/
def suspensionList (seasonStart : Date) (all : List Suspension) : List Nat :=
  (all.filter (servingOn seasonStart)).map (·.athlete)

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 2 (vigor 1900-01-01). The list must be communicated at the latest by the start of the season. -/
def listInTime (communicated seasonStart : Date) : Bool := decide (communicated ≤ seasonStart)

theorem lista_ignora_modalidade (t : Date) (l : List Suspension) :
    suspensionList t (l.map fun s => { s with sport := 0 }) = suspensionList t l := by
  simp only [suspensionList, List.filter_map, List.map_map, Function.comp_def]
  congr 1

theorem lista_completa (t : Date) (l : List Suspension) (a : Nat) :
    a ∈ suspensionList t l ↔ ∃ s ∈ l, s.athlete = a ∧ servingOn t s = true := by
  simp only [suspensionList, List.mem_map, List.mem_filter]
  constructor
  · rintro ⟨s, ⟨h1, h2⟩, h3⟩; exact ⟨s, h1, h3, h2⟩
  · rintro ⟨s, h1, h3, h2⟩; exact ⟨s, ⟨h1, h2⟩, h3⟩

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 3 (vigor 1900-01-01). A federation with competitions involving animals must report to ADoP the controls done and their results. -/
def animalFederationMustReport (hasAnimalCompetitions : Bool) : Bool := hasAnimalCompetitions

/-- Facts that open the exceptions of art. 90 n.º 4. -/
structure PrelimFacts where
  askedPublicly : Bool
  athleteConsents : Bool
  athleteBreachedConfidentiality : Bool
  athleteSpokePublicly : Bool

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 4 (vigor 1900-01-01). After notification of a potential violation and its communication, ADoP may disclose identity, substance or method, nature of the violation and provisional suspension only if (a) publicly asked and the athlete consents or (b) the athlete breached confidentiality and spoke publicly. -/
def mayDisclosePreliminary (p : PrelimFacts) : Bool :=
  (p.askedPublicly && p.athleteConsents) || (p.athleteBreachedConfidentiality && p.athleteSpokePublicly)

theorem preliminary_closed_by_default :
    mayDisclosePreliminary ⟨false, false, false, false⟩ = false := by decide

/-- Events that start the 20 days of art. 90 n.º 5. -/
inductive FinalEvent
  | resJudicata
  | appealWaived
  | hearingWaived
  | settlement
  | newPeriodOrWarning

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 5 (vigor 1900-01-01). Last day for the public disclosure: 20 days after the date of the event. -/
def disclosureDeadline (_ : FinalEvent) (eventDate : Date) : Date := eventDate.addDays 20

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 5 (vigor 1900-01-01). The disclosure is in time iff made by the deadline. -/
def disclosureInTime (e : FinalEvent) (eventDate published : Date) : Bool :=
  decide (published ≤ disclosureDeadline e eventDate)

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 6 (vigor 1900-01-01). Final decisions on appeals: the same 20 days, read from the date of the decision. -/
def appealDisclosureInTime (decisionDate published : Date) : Bool :=
  decide (published ≤ decisionDate.addDays 20)

/-- The items n.º 5 requires in the disclosure. -/
structure Notice where
  nature : Bool
  sport : Bool
  ruleViolated : Bool
  name : Bool
  substanceOrMethod : Bool
  sanctions : Bool

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 5 (vigor 1900-01-01). The disclosure must contain all six items. -/
def Notice.complete (n : Notice) : Bool :=
  n.nature && n.sport && n.ruleViolated && n.name && n.substanceOrMethod && n.sanctions

/-- Category of the person sanctioned (n.º 12). -/
inductive Category
  | adult
  | minor
  | protectedAthlete
  | recreational

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 12 (vigor 1900-01-01). Publication is mandatory only when a violation was found and the person is not a minor, a protected or a recreational athlete (n.º 5, n.º 12). -/
def publicationMandatory (violationFound : Bool) (c : Category) : Bool :=
  violationFound && (match c with | .adult => true | _ => false)

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 10 (vigor 1900-01-01). When no violation is found, the information is published only with the authorisation of the person concerned; with a violation, publication is permitted (mandatory or optional under n.º 12). -/
def mayPublish (violationFound : Bool) (authorised : Bool) : Bool :=
  if violationFound then true else authorised

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 11 (vigor 1900-01-01). After an acquittal the decision is published in full or in a version accepted by the person, and only after authorisation (ADoP must seek it). -/
def acquittalPublication (authorised fullText versionAccepted : Bool) : Bool :=
  authorised && (fullText || versionAccepted)

theorem no_violation_never_mandatory (c : Category) :
    publicationMandatory false c = false := by cases c <;> rfl

theorem acquittal_needs_authorisation (full acc : Bool) :
    acquittalPublication false full acc = false := by simp [acquittalPublication]

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 7 (vigor 1900-01-01). A convicting decision must mention the duty of automatic publication. -/
def convictionWellFormed (isConviction mentionsPublication : Bool) : Bool :=
  !isConviction || mentionsPublication

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 8 (vigor 1900-01-01). The original disciplinary files are deposited at ADoP for 10 years from reception; true while `t` is not after the 10th anniversary. -/
def fileMustBeKept (received t : Date) : Bool := decide (t.key ≤ (addYears received 10).key)

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 9 (vigor 1900-01-01). ADoP, the LAD and WADA-accredited laboratories and staff may speak publicly on a pending case only in the general description and scientific aspects, or in answer to public comments attributed to or based on information from the athlete. -/
def mayCommentPendingCase (generalOrScientificOnly respondsToAthleteComments : Bool) : Bool :=
  generalOrScientificOnly || respondsToAthleteComments

/-- Recipients of the communication of n.º 13. -/
inductive Recipient
  | internationalFederation
  | wada
  | foreignNado
  deriving DecidableEq

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 13 (vigor 1900-01-01). Every final decision goes to the international federation and WADA, and also to the athlete's foreign national anti-doping authority if the athlete is foreign, holds a foreign licence or officially resides abroad. -/
def recipients (foreignAthlete foreignLicence foreignResidence : Bool) : List Recipient :=
  [.internationalFederation, .wada] ++
    (if foreignAthlete || foreignLicence || foreignResidence then [.foreignNado] else [])

/-- Languages for the summary of n.º 14. -/
inductive Lang
  | pt
  | en
  | fr
  | other

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 14 (vigor 1900-01-01). The summary sent with the copy of the decision must be in English or French. -/
def summaryLanguageOk : Lang → Bool
  | .en => true
  | .fr => true
  | _ => false

/-- Source: Lei 81/2021 [decreto] art. 90 n.º 15 (vigor 1900-01-01). The bodies notified under art. 45 n.º 3 (and the COP, CPP, national federation and team) stay bound by confidentiality until ADoP's public disclosure. -/
def boundByConfidentiality (adopPublished : Bool) : Bool := !adopPublished

theorem confidencialidade_sem_fim (c : Category) (h : c ≠ .adult) :
    publicationMandatory true c = false := by
  cases c <;> simp_all [publicationMandatory]

theorem disclosure_20_days_example :
    disclosureInTime .resJudicata ⟨2023, 1, 10⟩ ⟨2023, 1, 30⟩ = true ∧
    disclosureInTime .resJudicata ⟨2023, 1, 10⟩ ⟨2023, 1, 31⟩ = false := by decide

/-! ## Annex II, article 1: doping -/

/-- The eleven violations of annex II article 2. -/
inductive Viol
  | v21 | v22 | v23 | v24 | v25 | v26 | v27 | v28 | v29 | v210 | v211
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 1 (vigor 1900-01-01). Doping is the occurrence of one or more of the violations 2.1 to 2.11. -/
def isDoping (vs : List Viol) : Bool := !vs.isEmpty

theorem no_violation_no_doping : isDoping [] = false := rfl

/-! ## Annex II, article 2: anti-doping rule violations -/

/-- Who commits: the athlete, the athlete support personnel, or any other person. -/
inductive Actor
  | athlete
  | supportPersonnel
  | otherPerson
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 2 (vigor 1900-01-01). Who can commit each violation: 2.1 to 2.4 the athlete only; 2.6 the athlete (2.6.1) or support personnel (2.6.2); the rest the athlete or any other person. -/
def canCommit : Viol → Actor → Bool
  | .v21, a | .v22, a | .v23, a | .v24, a => a == .athlete
  | .v26, a => a == .athlete || a == .supportPersonnel
  | _, _ => true

theorem cada_infracao_tem_agente (v : Viol) : ∃ a, canCommit v a = true := by
  cases v <;> exact ⟨.athlete, by decide⟩

/-- Status of a substance or method in the list (art. 4.2.1). -/
inductive Proibicao
  | none
  | soEmCompeticao
  | sempre
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.2.1 (vigor 1900-01-01). A substance or method is prohibited at all times (in and out of competition) or only in competition. -/
def Proibicao.proibida : Proibicao → Bool → Bool
  | .none, _ => false
  | .soEmCompeticao, emCompeticao => emCompeticao
  | .sempre, _ => true

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.1.2 (vigor 1900-01-01). Sufficient proof of presence: A sample with B waived and not analysed; or B confirms A; or the confirmation part of a split sample confirms the first part or is waived. -/
def presencaProvada (prescindeB bNaoAnalisada bConfirma divididaConfirma divididaRenuncia : Bool) : Bool :=
  (prescindeB && bNaoAnalisada) || bConfirma || divididaConfirma || divididaRenuncia

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.1.3 (vigor 1900-01-01). Presence of the substance: any reported quantity, except for substances with a decision limit, for which the criterion of the list or technical document (2.1.4) must be met. -/
def presenca (qualquerQuantidade comLimite criterioCumprido : Bool) : Bool :=
  if comLimite then criterioCumprido else qualquerQuantidade

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.1 (vigor 1900-01-01). Violation 2.1: presence reported and proved by 2.1.2; no intent, fault, negligence or knowing use is required (2.1.1), and a TUE consistent with 4.4.1 excludes it. -/
def viol21 (presente provada : Bool) (aut : Bool) : Bool := presente && provada && !aut

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.2 (vigor 1900-01-01). Violation 2.2: use or attempted use of a prohibited substance or method; success is irrelevant (2.2.2) and a consistent TUE excludes it (4.4.1). -/
def viol22 (usou tentou _sucesso : Bool) (aut : Bool) : Bool := (usou || tentou) && !aut

theorem uso_sucesso_irrelevante (u t aut s s' : Bool) : viol22 u t s aut = viol22 u t s' aut := rfl

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.3 (vigor 1900-01-01). Violation 2.3 read literally: after notification by a competent person, evasion, refusal or resistance, or a failure without valid justification. -/
def viol23 (notificado fuga recusa resistencia falta justificacaoValida : Bool) : Bool :=
  notificado && (fuga || recusa || resistencia || (falta && !justificacaoValida))

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.3 (vigor 1900-01-01). Alternative reading: the valid justification excuses all four conducts. -/
def viol23_all (notificado fuga recusa resistencia falta justificacaoValida : Bool) : Bool :=
  notificado && (fuga || recusa || resistencia || falta) && !justificacaoValida

theorem leituras23_diferem (n f r s a j : Bool) :
    viol23 n f r s a j ≠ viol23_all n f r s a j ↔
      (n = true ∧ j = true ∧ (f = true ∨ r = true ∨ s = true)) := by
  cases n <;> cases f <;> cases r <;> cases s <;> cases a <;> cases j <;> decide

/-- Failures (missed tests and filing failures) are dates. A window of 12 months from `f` ends before its anniversary. -/
def inWindow (f g : Date) : Bool := decide (f ≤ g) && decide (g.key < f.key + 10000)

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.4 (vigor 1900-01-01). Violation 2.4: an athlete in a target group with any combination of three failures within 12 months. -/
def viol24 (grupoAlvo : Bool) (falhas : List Date) : Bool :=
  grupoAlvo && falhas.any fun f => 3 ≤ (falhas.filter (inWindow f)).length

theorem localizacao_mono (g : Bool) (fs gs : List Date) (h : viol24 g fs = true) :
    viol24 g (fs ++ gs) = true := by
  cases g
  · simp [viol24] at h
  · simp only [viol24, Bool.true_and, List.any_eq_true, decide_eq_true_eq] at h ⊢
    obtain ⟨f, hf, hl⟩ := h
    refine ⟨f, List.mem_append_left _ hf, ?_⟩
    rw [List.filter_append, List.length_append]
    omega

theorem localizacao_tres_em_12_meses :
    viol24 true [⟨2020, 3, 1⟩, ⟨2020, 9, 1⟩, ⟨2021, 2, 28⟩] = true ∧
    viol24 true [⟨2020, 3, 1⟩, ⟨2020, 9, 1⟩, ⟨2021, 3, 1⟩] = false ∧
    viol24 false [⟨2020, 3, 1⟩, ⟨2020, 9, 1⟩, ⟨2021, 2, 28⟩] = false := by decide

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.5 (vigor 1900-01-01). Violation 2.5: tampering or attempted tampering at any stage of doping control, by an athlete or other person. -/
def viol25 (manipulou tentou : Bool) : Bool := manipulou || tentou

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.6.1 (vigor 1900-01-01). Possession by an athlete: in competition of anything prohibited in competition, out of competition of anything prohibited out of competition, unless consistent with a TUE or otherwise justified. -/
def viol261 (p : Proibicao) (emCompeticao possui aut justificacao : Bool) : Bool :=
  possui && p.proibida emCompeticao && !(aut || justificacao)

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.6.2 (vigor 1900-01-01). Possession by support personnel, with the same in/out of competition test, related to an athlete, competition or training, unless consistent with an athlete's TUE or otherwise justified. -/
def viol262 (p : Proibicao) (emCompeticao possui relacionada aut justificacao : Bool) : Bool :=
  possui && relacionada && p.proibida emCompeticao && !(aut || justificacao)

theorem posse_fora_competicao_so_competicao (a j : Bool) :
    viol261 .soEmCompeticao false true a j = false := by
  simp [viol261, Proibicao.proibida]

theorem posse_em_competicao_sempre :
    viol261 .sempre true true false false = true := by decide

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.7 (vigor 1900-01-01). Violation 2.7: trafficking or attempted trafficking of a prohibited substance or method, by an athlete or other person. -/
def viol27 (traficou tentou : Bool) : Bool := traficou || tentou

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.8 (vigor 1900-01-01). Violation 2.8: administration or attempted administration to an athlete, in competition of anything prohibited in competition, out of competition of anything prohibited out of competition (a consistent TUE excludes it, 4.4.1). -/
def viol28 (p : Proibicao) (emCompeticao administrou tentou aut : Bool) : Bool :=
  (administrou || tentou) && p.proibida emCompeticao && !aut

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.9 (vigor 1900-01-01). Violation 2.9: intentional complicity or attempted complicity in another person's violation, attempted violation or breach of 10.14.1. -/
def viol29 (cumplicidadeIntencional : Bool) : Bool := cumplicidadeIntencional

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.10.1 (vigor 1900-01-01). Support personnel who trigger the prohibited association: serving a suspension (2.10.1.1), or outside the ADO's authority and convicted or facing proceedings for conduct that would be a violation (2.10.1.2), or representing or intermediating for such a person (2.10.1.3). -/
def pessoalProibido (suspenso condenadoOuEmProcesso representante : Bool) : Bool :=
  suspenso || condenadoOuEmProcesso || representante

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.10.2 (vigor 1900-01-01). Violation 2.10: association with such personnel, the ADO having proved knowledge, unless the athlete proves it was unrelated to professional or sport functions or could not have been avoided. -/
def viol210 (pessoalProibido associou saberProvadoPelaADO provouNaoRelacionada provouInevitavel : Bool) : Bool :=
  pessoalProibido && associou && saberProvadoPelaADO && !(provouNaoRelacionada || provouInevitavel)

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.10.1.2 (vigor 1900-01-01). The disqualification of that person lasts the longer of 6 years from the decision and the sanction period (in months). -/
def desqualificacaoMeses (sancaoMeses : Nat) : Nat := max 72 sancaoMeses

theorem desqualificacao_pelo_menos_seis_anos (s : Nat) : 72 ≤ desqualificacaoMeses s := by
  unfold desqualificacaoMeses; omega

theorem desqualificacao_cobre_sancao (s : Nat) : s ≤ desqualificacaoMeses s := by
  unfold desqualificacaoMeses; omega

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.10.2 (vigor 1900-01-01). An ADO that knows of support personnel meeting 2.10.1.1, 2.10.1.2 or 2.10.1.3 must report it to WADA. -/
def mustReportToWada (suspenso condenadoOuEmProcesso representante : Bool) : Bool :=
  pessoalProibido suspenso condenadoOuEmProcesso representante

/-- Source: Lei 81/2021 [anexo2] art. 2 n.º 2.11 (vigor 1900-01-01). Violation 2.11, when the conduct is not already 2.5: threatening or intimidating with intent to deter a good-faith report (2.11.1), or retaliating against a good-faith reporter, retaliation including acts without good-faith basis or disproportionate (2.11.2). -/
def viol211 (jaE25 : Bool) (ameacaComIntencao : Bool) (denunciaBoaFe retaliacao actoSemBoaFeOuDesproporcional : Bool) :
    Bool :=
  !jaE25 && (ameacaComIntencao || (denunciaBoaFe && (retaliacao || actoSemBoaFeOuDesproporcional)))

/-! ## Annex II, article 3: proof -/

/-- Standards of proof, in increasing strength. -/
inductive Padrao
  | probabilidade
  | satisfacaoPainel
  | alemDuvidaRazoavel
  deriving DecidableEq

/-- Strength of a standard. -/
def Padrao.rank : Padrao → Nat
  | .probabilidade => 0
  | .satisfacaoPainel => 1
  | .alemDuvidaRazoavel => 2

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.1 (vigor 1900-01-01). The ADO bears the burden of proving a violation to the satisfaction of the panel (above mere probability, below beyond reasonable doubt); where the Code puts the burden on the athlete, it is met on the balance of probabilities (except 3.2.2 and 3.2.3). -/
def padraoExigido (ondeADO : Bool) : Padrao := if ondeADO then .satisfacaoPainel else .probabilidade

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.1 (vigor 1900-01-01). The burden is met when the standard achieved is at least the required one. -/
def ónusCumprido (exigido alcancado : Padrao) : Bool := decide (exigido.rank ≤ alcancado.rank)

theorem padrao_ADO_entre :
    Padrao.probabilidade.rank < (padraoExigido true).rank ∧
    (padraoExigido true).rank < Padrao.alemDuvidaRazoavel.rank := by decide

theorem prova_probabilidade_nao_basta_para_ADO :
    ónusCumprido (padraoExigido true) .probabilidade = false := by decide

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.1 (vigor 1900-01-01). Analytical methods or decision limits approved by WADA after consultation, or peer reviewed, are presumed scientifically valid. -/
def metodoPresumidoValido (aprovadoAMA revistoPorPares : Bool) : Bool := aprovadoAMA || revistoPorPares

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.1 (vigor 1900-01-01). A challenge to the scientific validity is admissible only if WADA was first notified of it and of its grounds. -/
def contestacaoAdmissivel (notificouAMA : Bool) : Bool := notificouAMA

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.1 (vigor 1900-01-01). WADA may intervene, appear as amicus curiae or give evidence within 10 days from receiving the notice and the case file. -/
def prazoIntervencaoAMA (recebido : Date) : Date := recebido.addDays 10

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.2 (vigor 1900-01-01). Analysis by a WADA-accredited or approved lab is presumed correct; if the athlete shows a deviation from the International Standard for Laboratories that could reasonably cause the adverse finding, the ADO must show it did not. True when the result stands. -/
def resultadoLaboratorioSubsiste (labAprovado atletaMostraDesvio adoMostraNaoCausou : Bool) : Bool :=
  !labAprovado || !atletaMostraDesvio || adoMostraNaoCausou

/-- Basis of the violation, for the deviations of 3.2.3. -/
inductive Base
  | resultadoAnaliticoAdverso
  | passaporteBiologico
  | falhaLocalizacao
  deriving DecidableEq

/-- The deviations of 3.2.3 i) to iv) and any other. -/
inductive Desvio
  | recolhaOuManuseio
  | passaporte
  | notificacaoAmostraB
  | notificacaoLocalizacao
  | outro
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.3 (vigor 1900-01-01). Only the four listed deviations, each for its own kind of violation, can shift the burden to the ADO (i and iii: adverse analytical finding; ii: passport; iv: whereabouts failure). -/
def desvioInverteOnus : Desvio → Base → Bool
  | .recolhaOuManuseio, .resultadoAnaliticoAdverso => true
  | .passaporte, .passaporteBiologico => true
  | .notificacaoAmostraB, .resultadoAnaliticoAdverso => true
  | .notificacaoLocalizacao, .falhaLocalizacao => true
  | _, _ => false

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.3 (vigor 1900-01-01). Any other deviation never invalidates the evidence; a listed one does not either unless the athlete shows it could reasonably have caused the violation and the ADO fails to show it did not. True when the result stands. -/
def resultadoSubsiste (d : Desvio) (b : Base) (atletaMostra adoMostraNaoCausou : Bool) : Bool :=
  !desvioInverteOnus d b || !atletaMostra || adoMostraNaoCausou

theorem outro_desvio_nunca_invalida (b : Base) (x y : Bool) :
    resultadoSubsiste .outro b x y = true := by
  cases b <;> simp [resultadoSubsiste, desvioInverteOnus]

theorem desvio_amostra_nao_afeta_localizacao (x y : Bool) :
    resultadoSubsiste .recolhaOuManuseio .falhaLocalizacao x y = true := by
  simp [resultadoSubsiste, desvioInverteOnus]

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.4 (vigor 1900-01-01). Facts found by a court or professional disciplinary tribunal not under appeal are conclusive evidence against the person concerned, unless that person shows a breach of natural justice. -/
def factosConclusivos (decisaoJudicialOuDisciplinar pendenteRecurso violouJustica : Bool) : Bool :=
  decisaoJudicialOuDisciplinar && !pendenteRecurso && !violouJustica

/-- Source: Lei 81/2021 [anexo2] art. 3 n.º 3.2.5 (vigor 1900-01-01). The panel may draw an adverse inference if, after notice given reasonably in advance, the person refuses to attend or to answer questions. -/
def podeInferirContra (avisoRazoavel recusaComparecer recusaResponder : Bool) : Bool :=
  avisoRazoavel && (recusaComparecer || recusaResponder)

/-! ## Annex II, article 4: list, TUE, monitoring -/

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.1 (vigor 1900-01-01). The list or a revision enters into force three months after WADA publishes it, unless it says otherwise, with no further act by the ADO. -/
def listaEmVigor (publicada : Date) (outraData : Option Date) : Date :=
  match outraData with
  | some d => d
  | none => addMonths publicada 3

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.1 (vigor 1900-01-01). WADA publishes the list at least once a year: some publication falls in the calendar year `ano`. -/
def publicadaNoAno (publicacoes : List Date) (ano : Nat) : Bool := publicacoes.any fun d => d.y == ano

theorem lista_2021_11_30 : listaEmVigor ⟨2021, 11, 30⟩ none = ⟨2022, 2, 28⟩ := by decide

/-- A substance's entry in the list. -/
structure Entrada where
  proibicao : Proibicao
  indicadaNaoEspecifica : Bool
  indicadaRecreativa : Bool

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.2.2 (vigor 1900-01-01). For art. 10 every prohibited substance not indicated as non-specific is a specific substance; a method is specific only if the list expressly says so. -/
def Entrada.substanciaEspecifica (e : Entrada) : Bool := decide (e.proibicao ≠ .none) && !e.indicadaNaoEspecifica

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.2.2 (vigor 1900-01-01). A prohibited method is specific only on express indication in the list. -/
def metodoEspecifico (indicadoExpressamente : Bool) : Bool := indicadoExpressamente

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.2.3 (vigor 1900-01-01). A recreational substance is a prohibited substance identified as such in the list; for new classes (4.2.4) the WADA Executive Committee makes that classification. -/
def Entrada.recreativa (e : Entrada) : Bool := decide (e.proibicao ≠ .none) && e.indicadaRecreativa

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.3 (vigor 1900-01-01). A substance or method is a candidate for listing if WADA finds two of the three criteria (performance, health risk, spirit of sport) or masking potential (4.3.2). -/
def candidataALista (desempenho saude espirito mascara : Bool) : Bool :=
  (([desempenho, saude, espirito].filter id).length ≥ 2) || mascara

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.3.3 (vigor 1900-01-01). WADA's determination on listing and classification cannot be challenged by the athlete or other person, on any ground. -/
def classificacaoContestavel (_fundamento : Bool) : Bool := false

theorem um_criterio_nao_basta :
    candidataALista true false false false = false ∧ candidataALista true true false false = true ∧
    candidataALista false false false true = true := by decide

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.1 (vigor 1900-01-01). Presence, use or attempted use, possession or administration is not a violation when consistent with a TUE. -/
def excluidaPorAUT (consistenteComAUT : Bool) : Bool := consistenteComAUT

/-- Level of the athlete for TUE purposes. -/
inductive Nivel
  | internacional
  | nacional
  | outro
  deriving DecidableEq

/-- Who decides on the TUE application. -/
inductive Autoridade
  | nado
  | federacaoInternacional
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.2 (vigor 1900-01-01). An athlete who is not international-level applies to the NADO (4.4.2); an international-level athlete applies to the international federation (4.4.3). -/
def autoridadeAUT : Nivel → Autoridade
  | .internacional => .federacaoInternacional
  | _ => .nado

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.5 (vigor 1900-01-01). If sampled an athlete who is neither international nor national level and who is using the substance for therapeutic reasons, the ADO must let the athlete apply for a retroactive TUE. -/
def aUTRetroativaPermitida (n : Nivel) (recolhidaAmostra usoTerapeutico : Bool) : Bool :=
  n == .outro && recolhidaAmostra && usoTerapeutico

/-- Where and when a TUE is valid. -/
structure Ambito where
  internacional : Bool
  nacional : Bool
  foraDeCompeticao : Bool
  deriving DecidableEq, Repr

/-- Valid everywhere. -/
def Ambito.tudo : Ambito := ⟨true, true, true⟩
/-- Valid nowhere. -/
def Ambito.nada : Ambito := ⟨false, false, false⟩
/-- National competitions and out-of-competition testing, not international competitions. -/
def Ambito.nacionalEFora : Ambito := ⟨false, true, true⟩
/-- International competitions and out-of-competition testing, not national competitions. -/
def Ambito.internacionalEFora : Ambito := ⟨true, false, true⟩

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.3.1 (vigor 1900-01-01). A NADO TUE meeting the criteria must be recognised by the IF; if the IF refuses it stays valid nationally and out of competition (not internationally) while WADA's review is pending or the NADO has not decided; if not referred to WADA, the NADO decides whether it stays valid nationally, provided the athlete is no longer international-level and does not compete internationally. -/
def tueNacional (federacaoRecusa : Bool) (remetidaAMA : Bool) (decisaoAMACumpre : Option Bool)
    (decisaoNADOMantem : Option Bool) (aindaInternacional : Bool) : Ambito :=
  if !federacaoRecusa then .tudo
  else
    match remetidaAMA, decisaoAMACumpre with
    | true, none => .nacionalEFora
    | true, some true => .tudo
    | _, _ =>
      match decisaoNADOMantem with
      | none => .nacionalEFora
      | some true => if aindaInternacional then .nada else .nacionalEFora
      | some false => .nada

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.3.1 (vigor 1900-01-01). The athlete or NADO has 21 days from the IF's notice to refer the refusal to WADA. -/
def remessaAMAEmTempo (notificacao remessa : Date) : Bool := decide (remessa ≤ notificacao.addDays 21)

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.3.2 (vigor 1900-01-01). A TUE granted by the IF: valid internationally and out of competition; valid nationally too once the 21 days for the NADO to refer it to WADA have run without referral; if referred, not nationally until WADA decides, and then WADA's finding that it meets the criteria makes it valid everywhere, otherwise nowhere. -/
def tueInternacional (concedida : Bool) (diasDesdeNotificacao : Nat) (nadoRemeteu : Bool)
    (decisaoAMACumpre : Option Bool) : Ambito :=
  if !concedida then .nada
  else
    match nadoRemeteu, decisaoAMACumpre with
    | true, some true => .tudo
    | true, some false => .nada
    | true, none => .internacionalEFora
    | false, _ => if 21 < diasDesdeNotificacao then .tudo else .internacionalEFora

theorem tue_nacional_pendente_nunca_internacional (r : Bool) (n : Option Bool) (a : Bool) :
    (tueNacional true r none n a).internacional = false := by
  rcases r with _ | _ <;> rcases n with _ | _ | _ <;> cases a <;>
    simp [tueNacional, Ambito.nacionalEFora, Ambito.nada]

theorem tue_nacional_recusada_nunca_internacional_sem_AMA (n : Option Bool) (a : Bool) (r : Bool) (w : Option Bool)
    (h : w ≠ some true ∨ r = false) :
    (tueNacional true r w n a).internacional = false := by
  rcases r with _ | _ <;> rcases w with _ | _ | _ <;> rcases n with _ | _ | _ <;> cases a <;>
    simp_all [tueNacional, Ambito.nacionalEFora, Ambito.nada, Ambito.tudo]

theorem tue_internacional_nacional_so_apos_21_dias (d : Nat) (h : d ≤ 21) :
    (tueInternacional true d false none).nacional = false := by
  simp [tueInternacional, Nat.not_lt.mpr h, Ambito.internacionalEFora]

theorem tue_internacional_nacional_apos_21_dias (d : Nat) (h : 21 < d) :
    (tueInternacional true d false none).nacional = true := by
  simp [tueInternacional, h, Ambito.tudo]

theorem tue_remetida_sem_decisao_nunca_nacional (d : Nat) :
    (tueInternacional true d true none).nacional = false := rfl

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.4 (vigor 1900-01-01). At a major event the athlete may use the substance if the event organiser grants a TUE or must recognise an existing one (the organiser's refusal can be appealed only to its independent body); an existing NADO or IF TUE stays valid outside the event whatever happens. -/
def usoPermitidoNoEvento (temAUTExistente organizadorRecusa recursoProcedente aUTDoEvento : Bool) : Bool :=
  aUTDoEvento || (temAUTExistente && (!organizadorRecusa || recursoProcedente))

theorem evento_recusa_sem_recurso :
    usoPermitidoNoEvento true true false false = false := rfl

/-- Decisions on a TUE, for the forum of appeal. -/
inductive DecisaoAUT
  | nadoRecusaNaoInternacional
  | federacaoNaoRevistaOuMantidaPelaAMA
  | amaReverte
  | organizadorEventoRecusa
  deriving DecidableEq

/-- Forums. -/
inductive Foro
  | orgaoRecursoNacional
  | cas
  | entidadeIndependenteDoEvento
  deriving DecidableEq

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.7 (vigor 1900-01-01). Appeal forum: NADO refusal to the national appeal body (4.4.2); IF decision not reviewed or not reversed by WADA, and WADA reversal, only to CAS (4.4.7, 4.4.8); event organiser's refusal only to its independent body (4.4.4.3). -/
def foroRecurso : DecisaoAUT → Foro
  | .nadoRecusaNaoInternacional => .orgaoRecursoNacional
  | .federacaoNaoRevistaOuMantidaPelaAMA => .cas
  | .amaReverte => .cas
  | .organizadorEventoRecusa => .entidadeIndependenteDoEvento

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.6 (vigor 1900-01-01). WADA must review an IF's refusal to recognise a NADO TUE, and an IF grant, when submitted to it; it reverses the decision under review iff it does not meet the criteria. -/
def amaDeveRever (submetidaPorAtletaOuNADO : Bool) : Bool := submetidaPorAtletaOuNADO

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.6 (vigor 1900-01-01). WADA reverses a TUE decision iff it does not meet the criteria of the International Standard. -/
def amaReverteDecisao (cumpreCriterios : Bool) : Bool := !cumpreCriterios

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.4.9 (vigor 1900-01-01). Failing to decide a duly instructed TUE request or review within a reasonable time counts as a refusal, opening the review and appeal rights. -/
def indeferimentoTacito (decidiu prazoRazoavelEsgotado : Bool) : Bool := !decidiu && prazoRazoavelEsgotado

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.5 (vigor 1900-01-01). The reported use or detected presence of a monitored substance is not a violation. -/
def monitorizadaConstituiViolacao (_usoOuPresenca : Bool) : Bool := false

/-- Source: Lei 81/2021 [anexo2] art. 4 n.º 4.5 (vigor 1900-01-01). WADA gives international federations and NADOs aggregated information by sport at least annually: the report is on time if issued within 12 months of the previous one. -/
def relatorioMonitorizacaoEmDia (anterior atual : Date) : Bool :=
  decide (atual.key ≤ (addYears anterior 1).key)

end Law.Acts.Lei_81_2021.P002
