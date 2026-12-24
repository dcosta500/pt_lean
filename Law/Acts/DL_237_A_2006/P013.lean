import Law.Common
import Law.Prazos.Counting
import Law.Idades.Ages

/-!
# DL 237-A/2006 (Regulamento da Nacionalidade Portuguesa, anexo): arts. 8-10-A, 14, 19-25, 27, 30-B, 32, 36

## Articles formalized
* art. 8: attribution by will to children of a Portuguese parent born abroad (two forms, who may declare for an
  inscription, proof of the parent's nationality, notification of the Portuguese parent and its exemption, electronic
  declaration of a birth less than one year old).
* art. 9: where the birth inscription is made, the two witnesses for an applicant over 14 without identification or
  foreign birth certificate, where the declarations may be made.
* art. 10: attribution to children born in Portugal of foreigners (opt-out, residence of a parent at the birth,
  declaration at the registration, proof of legal residence / residence regardless of title, special mention, official
  obtaining of the documents).
* art. 10-A: attribution to grandchildren of a Portuguese by origin (declaration, effective link = language + no
  conviction + no terrorism threat).
* art. 14: acquisition by marriage / união de facto (more than three years, judicial recognition, partner's declaration
  less than three months old and its two forms).
* arts. 19, 20, 20-A, 21, 23, 24, 24-A, 24-B, 24-C: the naturalisation routes (eligibility conditions, mandatory or
  discretionary grant, the table of criminal-record certificates each route requires).
* art. 24-A n.º 7: the 20-year custody of the documents by the Jewish community.
* art. 25: the means of proof of the knowledge of Portuguese (two school years, A2 or higher, 100 hours, minor
  declaration, adapted test, CPLP schooling, presumption for natural and national of a CPLP country, insufficiency
  after consultation, minimum age for the test).
* art. 27: the naturalisation procedure (liminary rejection, the 30/30/30(+60)/45/30-day periods, routing to the
  minister, presumption of notification by registered letter).
* art. 30-B: consolidation after 10 years of good-faith holding, 18 months for minors registered in Portugal.
* art. 32: channels of the declarations, date at which they count as made, liminary rejection and its effect.
* art. 36: proof of statelessness and the presumption after three months without an answer.

## Modelling choices and readings
* Dates are `Law.Date`; years and months are added with `Law.Prazos.addMonths` (CC art. 279 c), the end-of-month rule).
  "Há pelo menos N anos" is `start + N ≤ t`, "há mais de N anos" is `start + N < t`, "há menos de N" is `t < start + N`.
* Periods "no prazo de N dias" run in working days, and an end on a day the service is closed
  moves (`Law.Prazos.cpaEnd`, CPA art. 87 b), c) and f)). For attribution, acquisition by will and
  loss of nationality (arts. 8 and 32) the Regulamento says it: the Código do Registo Civil
  applies «exceto no que se refere à contagem dos prazos e sua dilação […], casos em que se aplica
  subsidiariamente o Código do Procedimento Administrativo» (art. 41 n.º 9). That number does not
  name naturalisation (art. 27), and no other rule of the Regulamento counts those periods: the
  CPA applies to them as the general law, «subsidiariamente aos procedimentos administrativos
  especiais» (CPA art. 2 n.º 5).
* The dilação of CPA art. 88 (5, 15 or 30 days when the person lives outside the mainland or abroad,
  or gets an untranslated notification) is not included. Where it applies, the period only starts
  after it, and the caller gives its last day as the starting day.
* "Condenados ... em pena de prisão igual ou superior a três anos" is the longest final prison sentence in months,
  `36 ≤ months`. "Perigo ou ameaça ... terrorismo" is a Boolean input (it is a finding of the PJ / UCFE, art. 27 n.º 7).
* "Idade de imputabilidade penal" is 16 (`Law.Idades.Ages.inimputableAge`, CP art. 19). "Maiores ou emancipados" is
  `18 ≤ age ∨ emancipated`.
* Art. 9 n.º 2 "maior de 14 anos": both readings, completed 14 (`14 ≤ y`) and more than 14 (`14 < y`); they differ
  exactly at 14 (`over14_readings_differ`). `art9Witnesses` takes the chosen reading as a Boolean.
* Art. 10 n.º 1: "resida legalmente ... ou aqui resida, independentemente de título, há pelo menos um ano". Reading A
  (main): the one-year term qualifies only residence regardless of title; legal residence at the birth suffices. Reading
  B: one year for both. Under B the legal-residence branch adds nothing once legal residence also counts as residence
  regardless of title (`art10_readingB_legal_redundant`), which
  supports A; `art10_readings_differ` gives the case.
* Art. 20 n.º 3 b): "sempre que o menor tenha completado a idade de imputabilidade penal" is read as governing the whole
  alínea (no certificate at all for a minor under 16), consistent with n.º 2.
* Art. 37 n.º 8 (dispensation of the certificates of the countries of birth / nationality when the applicant lived in
  another country after 16) is applied to every route as a general rule, also where the route does not repeat it.
* Art. 27 n.º 6 "prorrogação, por prazo não superior a 60 dias": reading R1 (main), the extension adds at most 60 days
  (total 90); reading R2, the extended period is at most 60 days in total. Both are given.
* The calendar `biz` of art. 27 n.º 15 is a parameter; that of the law is the national one,
  `Law.Prazos.pt.biz`.
* Art. 27 n.º 15: "terceiro dia útil posterior ao do registo ou no primeiro dia útil seguinte a esse, quando esse dia
  não seja útil". Reading R1 (literal): the third business day; then the second clause can never apply
  (`art27_n15_R1_fallback_idle`). Reading R2: the third calendar day, moved to the next business day. R2 is never later
  than R1 (`art27_n15_R2_le_R1`) and is earlier for a letter registered on a Friday (`art27_n15_friday`).
* Judgments the text leaves to the authority (registrar "considere necessário", "tradição de pertença", "ligação
  efetiva e duradoura", doubts on a certificate, good faith, the minister's discretion under "pode conceder") are
  Boolean inputs. Discretionary routes return eligibility, never the grant.
* The lists of documents that instruct each request are inputs (`instructed`), except the criminal-record certificates,
  whose required countries differ between routes and are tabulated (`certRequired`).
* Comparators from Lei 37/1981 as republished by LO 1/2026 (vigor 2026-05-19) are marked "Comparator" and are not
  citations of this batch.

## Notes (not findings)
* Art. 30-B n.º 2 keeps 18 months for minors with birth in the Portuguese civil registry, while Lei
  37/81 art. 12-B has only the 10-year term (its n.º 4 was revoked by LO 1/2026 art. 5)
  (`art30B_vs_lei_12B`). This is an observation, not a finding: LO 1/2026 art. 4 («O Governo procede
  às necessárias alterações ao Regulamento da Nacionalidade Portuguesa […] no prazo de 90 dias a
  contar da publicação da presente lei») provides for the interval until the Regulamento is adapted,
  art. 7 n.º 2 keeps the earlier Lei only for the pending procedures, and for the new ones the Lei
  prevails.
* `lo1_2026_deadline_lapsed` is only a date: the 90 days of LO 1/2026 art. 4 ended on 2026-08-16. It
  is not a finding. A delay of the Government would not be a defect of the text, and the DB, which
  has no amendment of the Regulamento after 2023-10-29, does not prove that there is none.

* The Regulamento has no amendment in the DB after 2023-10-29 and is yet to be adapted to the
  Lei 37/81 that LO 1/2026 amended (vigor 2026-05-19). The differences below were findings and were
  withdrawn, for the reasons given for art. 30-B n.º 2: the Lei deals with each case, prevails over
  the Regulamento that implements it, and LO 1/2026 art. 4 orders the adaptation. The theorems only
  record what the Regulamento is yet to follow in the new procedures:
  - art. 10 n.º 1 asks that a parent reside legally «ou aqui resida, independentemente de título, há
    pelo menos um ano»; Lei art. 1 n.º 1 f) asks for a declaration and that a parent «resida
    legalmente no território português há pelo menos cinco anos» (`art10_vs_lei_1f`);
  - art. 19 n.º 1 b) asks for legal residence «há pelo menos cinco anos»; Lei art. 6 n.º 1 b) «há
    pelo menos sete anos […] ou 10 anos», by nationality (`art19_vs_lei_6_1b`);
  - art. 20 n.º 1 asks for «uma das seguintes condições»; Lei art. 6 n.º 2 for requirements
    «cumulativamente preenchidos», among them five years of legal residence of a parent
    (`art20_vs_lei_6_2`);
  - arts. 20-A n.º 1 and 21 n.º 1 say «concede»; Lei art. 6 n.os 4 and 6 «pode conceder»
    (`grant_modes_differ_r20A_r21`);
  - art. 19 n.º 1 d) bars on «pena de prisão igual ou superior a três anos», for any crime;
    Lei art. 6 n.º 1 f) on «pena de prisão efetiva superior a 3 anos», for listed crimes, and n.º 14
    makes it a «presunção ilidível» (`conviction_bar_vs_lei`);
  - art. 25 n.º 9 presumes the language for «naturais e nacionais de países de língua oficial
    portuguesa»; Lei art. 6 n.º 10 for «os nacionais» of those countries
    (`language_presumption_vs_lei`);
  - arts. 23 and 24-A regulate Lei art. 6 n.os 5 and 7, revoked by LO 1/2026 art. 5 (text only, no
    theorem).

## Findings
None.

## Left out
Art. 8 n.º 2 and the document lists (inputs only); art. 25 n.º 3 (fee set by portaria), n.º 10 (EU residence proof
channels); art. 27 n.ºs 1, 5, 7, 8, 13 (routing, competence, updating of information); art. 30-B n.º 3 (form of the
request); art. 24-A n.ºs 4-6, 8-10 (content of the certificate, evidence, custody of originals).
-/

namespace Law.Acts.DL_237_A_2006.P013

open Law
open Law.Prazos (cpaEnd pt)

/-! ## Helpers -/

/-- `t` plus `n` years (CC art. 279 c) through `addMonths`). -/
def addYears (t : Date) (n : Nat) : Date := Law.Prazos.addMonths t (12 * n)

/-- "Há pelo menos `n` anos" at `t`. -/
def atLeastYears (start t : Date) (n : Nat) : Bool := decide (addYears start n ≤ t)

/-- "Há mais de `n` anos" at `t`. -/
def moreThanYears (start t : Date) (n : Nat) : Bool := decide (addYears start n < t)

/-- Completed the age of criminal responsibility (16). -/
def reachedImputability (age : Nat) : Bool := decide (16 ≤ age)

theorem reachedImputability_iff (a : Nat) :
    reachedImputability a = true ↔ ¬ Law.Idades.Ages.inimputableAge a := by
  unfold reachedImputability Law.Idades.Ages.inimputableAge; simp [Nat.not_lt]

/-- "Maiores ou emancipados à face da lei portuguesa". -/
def adultOrEmancipated (age : Nat) (emancipated : Bool) : Bool := decide (18 ≤ age) || emancipated

/-- The two negative requirements repeated across the routes. -/
structure Conduct where
  /-- longest prison sentence (months), final judgment, for a crime punishable under Portuguese law; 0 if none -/
  finalPrisonMonths : Nat
  /-- danger or threat to national security or defence through terrorism-related activities -/
  terrorThreat : Bool
  deriving Repr

/-- Not sentenced to prison "igual ou superior a três anos". -/
def noBarringConviction (c : Conduct) : Bool := decide (c.finalPrisonMonths < 36)

/-- Both negative requirements. -/
def clean (c : Conduct) : Bool := noBarringConviction c && !c.terrorThreat

/-! ## Art. 8: children of a Portuguese parent born abroad -/

inductive Art8Form | declaration | inscription
  deriving DecidableEq, Repr

structure Art8Case where
  parentPortuguese : Bool
  bornAbroad : Bool
  form : Art8Form
  byOwn : Bool
  byRepresentative : Bool
  minor : Bool
  accompaniedNeedsRep : Bool
  parentNationalityProved : Bool
  deriving Repr

/-- Source: DL 237-A/2006 [anexo] art. 8 n.º 1 (vigor 2022-04-15). The will is shown by declaration (a) or by
inscription of the birth (b) on a declaration of the person, or of the legal representatives when the person is a minor
or an accompanied adult needing representation; n.º 2: proof of the nationality of one parent. -/
def art8Attribution (c : Art8Case) : Bool :=
  let declarantOk := match c.form with
    | .declaration => true
    | .inscription => c.byOwn || (c.byRepresentative && (c.minor || c.accompaniedNeedsRep))
  c.parentPortuguese && c.bornAbroad && declarantOk && c.parentNationalityProved

/-- Source: DL 237-A/2006 [anexo] art. 8 n.º 3 (vigor 2022-04-15). The Portuguese parent is notified when the registrar
deems it necessary and the interested person is an adult; n.º 4: not when the parent is dead and the death is in the
parent's Portuguese birth record. -/
def art8NotifyParent (registrarDeemsNecessary interestedAdult parentDeathOnRecord : Bool) : Bool :=
  registrarDeemsNecessary && interestedAdult && !parentDeathOnRecord

/-- Last day for the notified parent to reply: 30 working days.

Source: DL 237-A/2006 [anexo] art. 8 n.º 3 (vigor 2022-04-15); DL 237-A/2006 [anexo] art. 41 n.º 9
(vigor 2022-04-15); DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art8ParentReplyEnd (notifiedDay : Nat) : Nat := cpaEnd pt false notifiedDay 30

/-- Notified on 2 March 2026, the parent may reply until 14 April. In continuous days, the period
would end on 1 April. -/
theorem art8_parent_reply_working_days :
    Date.ofDays (art8ParentReplyEnd (Date.toDays ⟨2026, 3, 2⟩)) = ⟨2026, 4, 14⟩ := by
  decide +kernel

/-- Source: DL 237-A/2006 [anexo] art. 8 n.º 5 (vigor 2022-04-15). For the declaration of alínea a), a birth that
occurred less than one year before may be declared electronically (once the portaria exists). -/
def art8ElectronicAllowed (form : Art8Form) (birth declDate : Date) (portariaInForce : Bool) : Bool :=
  decide (form = .declaration) && decide (declDate < addYears birth 1) && portariaInForce

/-- A minor's inscription cannot be made by the representative of an adult who needs none. -/
theorem art8_representative_needs_incapacity (c : Art8Case) (h : c.form = .inscription) (ho : c.byOwn = false)
    (hm : c.minor = false) (ha : c.accompaniedNeedsRep = false) : art8Attribution c = false := by
  simp [art8Attribution, h, ho, hm, ha]

/-! ## Art. 9: birth inscription -/

inductive Office | consular | crc | crcExtension | civilRegistry
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 9 n.º 1 (vigor 2022-04-15). The inscription is made at the consular services or
at the Conservatória dos Registos Centrais. -/
def art9InscriptionOffice : Office → Bool
  | .consular | .crc => true
  | _ => false

/-- Source: DL 237-A/2006 [anexo] art. 9 n.º 3 (vigor 2022-04-15). The declarations for the inscription may be made
electronically, or in person at the consular services, the CRC, its extensions or any civil registry office. -/
def art9DeclarationOffice (_ : Office) : Bool := true

/-- Source: DL 237-A/2006 [anexo] art. 9 n.º 2 (vigor 2022-04-15). Two witnesses when the applicant is over 14
(`over14` in the chosen reading), not identified with a sufficient document and without a certificate of the foreign
birth record. -/
def art9Witnesses (over14 identified foreignCert : Bool) : Nat :=
  if over14 && !identified && !foreignCert then 2 else 0

def over14R1 (y : Nat) : Bool := decide (14 ≤ y)
def over14R3 (y : Nat) : Bool := decide (14 < y)

theorem over14_readings_differ (y : Nat) : over14R1 y ≠ over14R3 y ↔ y = 14 := by
  unfold over14R1 over14R3; by_cases h1 : 14 ≤ y <;> by_cases h2 : 14 < y <;> simp [h1, h2] <;> omega

/-- The declarations may be lodged at a civil registry office, the inscription itself cannot be made there. -/
theorem art9_declaration_wider_than_inscription :
    art9DeclarationOffice .civilRegistry = true ∧ art9InscriptionOffice .civilRegistry = false := by decide

/-! ## Art. 10: children of foreigners born in Portugal -/

structure Art10Case where
  bornInPT : Bool
  parentsInStateService : Bool
  declaredNotWant : Bool
  birth : Date
  /-- start of a parent's legal residence continuing to the birth, if any -/
  legalSince : Option Date
  /-- start of a parent's residence regardless of title continuing to the birth, if any -/
  anySince : Option Date
  deriving Repr

/-- Reading A: legal residence at the birth, or residence regardless of title for at least one year. -/
def art10ResidenceA (c : Art10Case) : Bool :=
  c.legalSince.any (fun s => decide (s ≤ c.birth)) || c.anySince.any (fun s => atLeastYears s c.birth 1)

/-- Reading B: at least one year for both kinds of residence. -/
def art10ResidenceB (c : Art10Case) : Bool :=
  c.legalSince.any (fun s => atLeastYears s c.birth 1) || c.anySince.any (fun s => atLeastYears s c.birth 1)

/-- Source: DL 237-A/2006 [anexo] art. 10 n.º 1 (vigor 2023-10-29). Born in Portugal, parents not serving their State,
no declaration of not wanting, a parent residing in Portugal at the birth as above (reading A by default). -/
def art10Attributed (c : Art10Case) (readingA : Bool := true) : Bool :=
  c.bornInPT && !c.parentsInStateService && !c.declaredNotWant &&
    (if readingA then art10ResidenceA c else art10ResidenceB c)

/-- Source: DL 237-A/2006 [anexo] art. 10 n.º 3 (vigor 2023-10-29). Proof of legal residence: residence title or
permit (a), AIMA certificate (b), or, for EU-national parents, the documents of Lei 37/2006 arts. 7, 9, 10, 11 (c). -/
def art10LegalProof (titleOrPermit aimaCert euParent euDocs : Bool) : Bool :=
  titleOrPermit || aimaCert || (euParent && euDocs)

/-- Source: DL 237-A/2006 [anexo] art. 10 n.º 2 (vigor 2023-10-29). At the registration: declaration that the parents
are not serving their State and a document proving residence (n.º 3 legal or n.º 4 regardless of title, documentally
proved); n.º 7: no document needed when the registry can obtain it electronically. -/
def art10AtRegistration (notInServiceDeclared legalProof anyTitleDocumented officiallyObtainable : Bool) : Bool :=
  notInServiceDeclared && (legalProof || anyTitleDocumented || officiallyObtainable)

/-- Source: DL 237-A/2006 [anexo] art. 10 n.º 5 (vigor 2023-10-29). The record carries the special mention that the
parents are not serving their State; n.º 6: the nationality is proved by the record with that mention. -/
def art10ProvesNationality (recordWithMention : Bool) : Bool := recordWithMention

/-- Under reading B, once the legal residence is also counted as residence regardless of title (same start), the
legal-residence branch adds nothing. -/
theorem art10_readingB_legal_redundant (c : Art10Case) (h : c.anySince = c.legalSince) :
    art10ResidenceB c = c.anySince.any (fun s => atLeastYears s c.birth 1) := by
  unfold art10ResidenceB; rw [h]; simp

/-- A parent legally resident for one month at the birth: attribution under reading A, not under B. -/
theorem art10_readings_differ :
    let c : Art10Case := ⟨true, false, false, ⟨2025, 6, 1⟩, some ⟨2025, 5, 1⟩, some ⟨2025, 5, 1⟩⟩
    art10Attributed c true = true ∧ art10Attributed c false = false := by decide

/-- Comparator: Lei 37/1981 [corpo] art. 1 n.º 1 f) (vigor 2026-05-19), not a citation of this batch. Born in
Portugal of foreigners not serving their State, declaration of wanting to be Portuguese, a parent legally resident for
at least five years at the birth. -/
def leiArt1f (c : Art10Case) (declaredWant : Bool) : Bool :=
  c.bornInPT && !c.parentsInStateService && declaredWant && c.legalSince.any (fun s => atLeastYears s c.birth 5)

/-- Not a finding: a child born in 2027 to a parent resident (without title) for one year, nobody
declaring anything, is Portuguese under art. 10 n.º 1 (either reading) and not under the Lei. The
Lei prevails and LO 1/2026 art. 4 orders the adaptation of the Regulamento. -/
theorem art10_vs_lei_1f :
    let c : Art10Case := ⟨true, false, false, ⟨2027, 6, 1⟩, none, some ⟨2026, 6, 1⟩⟩
    art10Attributed c true = true ∧ art10Attributed c false = true ∧ leiArt1f c false = false ∧
      leiArt1f c true = false := by decide

/-! ## Art. 10-A: grandchildren of a Portuguese by origin -/

/-- Source: DL 237-A/2006 [anexo] art. 10-A n.º 2 (vigor 2022-04-15). Effective link: sufficient knowledge of Portuguese
(art. 25), no final prison sentence of three years or more, no terrorism-related threat. -/
def art10ALink (languageProved : Bool) (c : Conduct) : Bool := languageProved && clean c

/-- Source: DL 237-A/2006 [anexo] art. 10-A n.º 1 (vigor 2022-04-15). An ascendant of the second degree in the direct
line with original Portuguese nationality not lost, declaration of wanting (a), effective link (b); n.º 3: the
declaration is instructed (inputs). -/
def art10AAttribution (grandparentOriginalNotLost declared languageProved instructed : Bool) (c : Conduct) : Bool :=
  grandparentOriginalNotLost && declared && art10ALink languageProved c && instructed

/-! ## Art. 14: marriage and união de facto -/

/-- Source: DL 237-A/2006 [anexo] art. 14 n.º 1 (vigor 2022-04-15). Married to a Portuguese for more than three years,
declaration during the marriage; n.º 3: instructed with the marriage and birth certificates (input). -/
def art14Marriage (marriage decl : Date) (marriageSubsists instructed : Bool) : Bool :=
  moreThanYears marriage decl 3 && marriageSubsists && instructed

/-- Source: DL 237-A/2006 [anexo] art. 14 n.º 4 (vigor 2022-04-15). The Portuguese partner's declaration confirming the
union must have been made less than three months before the nationality declaration; n.º 5: in person at a registry
or consular office (a) or in a signed document with the number, date and issuer of the partner's ID card (b). -/
def art14PartnerDeclOk (partnerDecl decl : Date) (inPerson signedWithId : Bool) : Bool :=
  decide (decl < Law.Prazos.addMonths partnerDecl 3) && (inPerson || signedWithId)

/-- Source: DL 237-A/2006 [anexo] art. 14 n.º 2 (vigor 2022-04-15). Cohabiting with a Portuguese for more than three
years, regardless of sex, judicial recognition of the union obtained beforehand; n.º 4: sentence, birth certificate and
the partner's fresh declaration. -/
def art14Union (cohabStart decl : Date) (recognitionBefore instructed : Bool) (partnerDecl : Date)
    (inPerson signedWithId : Bool) : Bool :=
  moreThanYears cohabStart decl 3 && recognitionBefore && instructed && art14PartnerDeclOk partnerDecl decl inPerson signedWithId

/-- "Há mais de três anos" is strict: on the third anniversary the declaration is too early. -/
theorem art14_third_anniversary_too_early :
    art14Marriage ⟨2023, 3, 10⟩ ⟨2026, 3, 10⟩ true true = false ∧
      art14Marriage ⟨2023, 3, 10⟩ ⟨2026, 3, 11⟩ true true = true := by decide

/-! ## Naturalisation routes (arts. 19-24-C) -/

/-- Source: DL 237-A/2006 [anexo] art. 19 n.º 1 (vigor 2023-10-29). Adult or emancipated (a), legal residence of at least
five years (b; completed years counted as the Lei prescribes), language (c), no conviction (d), no threat (e); n.º 2:
instructed, incl. the AIMA document of five years' legal residence. Mandatory ("concede"). -/
def art19Eligible (age : Nat) (emancipated : Bool) (legalResidenceYears : Nat) (language instructed : Bool)
    (c : Conduct) : Bool :=
  adultOrEmancipated age emancipated && decide (5 ≤ legalResidenceYears) && language && clean c && instructed

/-- Source: DL 237-A/2006 [anexo] art. 20 n.º 1 (vigor 2022-04-15). Minor born in Portugal of foreigners, at the request
one of: a parent resident regardless of title during the five years immediately before (a), a parent legally resident
(b), at least one school year in Portugal (c); n.º 2: from 16, no conviction and no threat. Mandatory. -/
def art20Eligible (age : Nat) (bornInPT foreignParents : Bool) (parentResidenceStart : Option Date)
    (parentLegalResident : Bool) (schoolYearsPT : Nat) (request : Date) (instructed : Bool) (c : Conduct) : Bool :=
  decide (age < 18) && bornInPT && foreignParents &&
    (parentResidenceStart.any (fun s => atLeastYears s request 5) || parentLegalResident || decide (1 ≤ schoolYearsPT)) &&
    (!reachedImputability age || clean c) && instructed

/-- Source: DL 237-A/2006 [anexo] art. 20-A n.º 1 (vigor 2022-04-15). Under 18, taken in by an institution with a
cooperation agreement after a definitive protection measure; n.º 2: from 16, no conviction and no threat; n.º 5: they
count as residents. Mandatory. -/
def art20AEligible (age : Nat) (inAgreementInstitution definitiveMeasure instructed : Bool) (c : Conduct) : Bool :=
  decide (age < 18) && inAgreementInstitution && definitiveMeasure && (!reachedImputability age || clean c) && instructed

/-- Source: DL 237-A/2006 [anexo] art. 20-A n.º 5 (vigor 2022-04-15). Deemed resident in Portugal for naturalisation. -/
def art20ADeemedResident (age : Nat) (inAgreementInstitution : Bool) : Bool := decide (age < 18) && inAgreementInstitution

/-- Source: DL 237-A/2006 [anexo] art. 21 n.º 1 (vigor 2022-04-15). Former Portuguese who never acquired another
nationality: adult or emancipated, no conviction, no threat; n.º 3: the request states why it was lost. Mandatory. -/
def art21Eligible (age : Nat) (emancipated lostPortuguese neverOther instructed : Bool) (c : Conduct) : Bool :=
  lostPortuguese && neverOther && adultOrEmancipated age emancipated && clean c && instructed

/-- Source: DL 237-A/2006 [anexo] art. 23 n.º 1 (vigor 2022-04-15). Born in Portugal, resident here in the five years
immediately before the request, a foreign parent resident here (any title) at the birth; adult or emancipated, language,
no conviction, no threat. Mandatory. -/
def art23Eligible (age : Nat) (emancipated bornInPT : Bool) (ownResidenceStart : Option Date)
    (parentResidentAtBirth language instructed : Bool) (request : Date) (c : Conduct) : Bool :=
  bornInPT && ownResidenceStart.any (fun s => atLeastYears s request 5) && parentResidentAtBirth &&
    adultOrEmancipated age emancipated && language && clean c && instructed

inductive Art24Category | formerNotStateless | descendantOfOriginal | communityMember | relevantServices
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 24 n.º 1 (vigor 2022-04-15). Discretionary ("pode conceder"): one of the four
categories, adult or emancipated, no conviction, no threat; n.ºs 3-5: proof of the category (inputs). -/
def art24Eligible (cats : List Art24Category) (age : Nat) (emancipated categoryProved instructed : Bool)
    (c : Conduct) : Bool :=
  !cats.isEmpty && categoryProved && adultOrEmancipated age emancipated && clean c && instructed

/-- Source: DL 237-A/2006 [anexo] art. 24-A n.º 1 (vigor 2022-04-15). Discretionary: Sephardic descendant, adult or
emancipated, no conviction, no threat, tradition of belonging shown by objective requirements (d, judgment); n.º 3 d):
documents of inherited rights or regular travel only count when they show a lasting link (judgment, folded in
`instructed`). -/
def art24AEligible (sephardicDescendant traditionShown : Bool) (age : Nat) (emancipated instructed : Bool)
    (c : Conduct) : Bool :=
  sephardicDescendant && adultOrEmancipated age emancipated && clean c && traditionShown && instructed

/-- Source: DL 237-A/2006 [anexo] art. 24-A n.º 7 (vigor 2022-04-15). The community keeps the documents for 20 years
(the text gives no start; `start` is an input). -/
def art24ACustodyEnd (start : Date) : Date := addYears start 20

/-- Source: DL 237-A/2006 [anexo] art. 24-B n.º 1 (vigor 2022-04-15). Discretionary: ascendant of an original Portuguese
citizen, filiation established at the citizen's birth, resident here (any title) for the five years immediately before
the request, adult or emancipated, language, no conviction, no threat. -/
def art24BEligible (ascendantOfOriginal establishedAtBirth : Bool) (residenceStart : Option Date) (request : Date)
    (age : Nat) (emancipated language instructed : Bool) (c : Conduct) : Bool :=
  ascendantOfOriginal && establishedAtBirth && residenceStart.any (fun s => atLeastYears s request 5) &&
    adultOrEmancipated age emancipated && language && clean c && instructed

/-- Source: DL 237-A/2006 [anexo] art. 24-C n.º 1 (vigor 2022-04-15). Mandatory: did not keep Portuguese nationality
under DL 308-A/75 art. 2, not serving their State after the loss, stayed and stays in Portugal (any title), no
conviction, no threat; n.º 2 c): stay since before 25 April 1974 (`stayStart`). -/
def art24C1Eligible (lostUnder308A servedOwnState staysInPT : Bool) (stayStart : Date) (instructed : Bool)
    (c : Conduct) : Bool :=
  lostUnder308A && !servedOwnState && staysInPT && decide (stayStart < ⟨1974, 4, 25⟩) && clean c && instructed

/-- Source: DL 237-A/2006 [anexo] art. 24-C n.º 3 (vigor 2022-04-15). Mandatory: child born in Portugal of a person of
n.º 1, not Portuguese by origin, no conviction, no threat. -/
def art24C3Eligible (parentEligibleUnderN1 bornInPT originalAttributed instructed : Bool) (c : Conduct) : Bool :=
  parentEligibleUnderN1 && bornInPT && !originalAttributed && clean c && instructed

/-- Art. 24-C n.º 1 asks no age: a minor can qualify, unlike every other adult route. -/
theorem art24C1_no_age (c : Conduct) (h : clean c = true) :
    art24C1Eligible true false true ⟨1970, 1, 1⟩ true c = true := by
  simp [art24C1Eligible, h]; decide

/-! ### Criminal-record certificates required by each route -/

inductive Route | r10A | r19 | r20 | r20A | r21 | r23 | r24 | r24A | r24B | r24C1 | r24C3
  deriving DecidableEq, Repr

inductive CertCountry | portugal | birth | nationality | residence
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 19 n.º 2 d) (vigor 2023-10-29); art. 10-A n.º 3 c), art. 20 n.º 3 b),
art. 20-A n.º 3 b), art. 21 n.º 2 c), art. 23 n.º 2 c), art. 24 n.º 2 b), art. 24-A n.º 3 b), art. 24-B n.º 2 d),
art. 24-C n.º 2 d) and n.º 4 c) (vigor 2022-04-15). Whether a criminal-record certificate of that kind of country is
required. `residedAfter16` is whether the applicant lived in that country after 16; `minor16` (art. 20 only) whether
the minor has reached 16; `livedElsewhereAfter16` triggers the dispensation of art. 37 n.º 8 for birth / nationality. -/
def certRequired (r : Route) (k : CertCountry) (residedAfter16 minor16 livedElsewhereAfter16 : Bool) : Bool :=
  match r, k with
  | .r20, _ => minor16 && (match k with
      | .portugal | .residence => true
      | _ => !livedElsewhereAfter16)
  | _, .portugal => true
  | .r23, .birth | .r24C3, .birth => false
  | .r21, .nationality => false
  | _, .birth | _, .nationality => !livedElsewhereAfter16
  | .r10A, .residence => true
  | _, .residence => residedAfter16

/-- Arts. 10-A and 20 ask for certificates of countries of residence before 16; art. 19 does not. -/
theorem cert_residence_before16 :
    certRequired .r10A .residence false false false = true ∧ certRequired .r20 .residence false true false = true ∧
      certRequired .r19 .residence false false false = false := by decide

/-! ### Mandatory or discretionary grant -/

inductive Grant | mandatory | discretionary
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 24 n.º 1 (vigor 2022-04-15) and art. 24-A n.º 1, art. 24-B n.º 1 ("pode
conceder"); art. 19, 20, 20-A, 21, 23, 24-C ("concede"). -/
def routeGrant : Route → Grant
  | .r24 | .r24A | .r24B => .discretionary
  | _ => .mandatory

/-- Comparator: Lei 37/1981 [corpo] art. 6 n.ºs 4 and 6 (vigor 2026-05-19): "O Governo pode conceder". -/
def leiGrant : Route → Option Grant
  | .r20A | .r21 => some .discretionary
  | _ => none

/-- Not a finding: the Regulamento still makes mandatory what the Lei makes discretionary. The
Lei prevails and LO 1/2026 art. 4 orders the adaptation of the Regulamento. -/
theorem grant_modes_differ_r20A_r21 :
    routeGrant .r20A = .mandatory ∧ leiGrant .r20A = some .discretionary ∧
      routeGrant .r21 = .mandatory ∧ leiGrant .r21 = some .discretionary := by decide

/-- Comparator: Lei 37/1981 [corpo] art. 6 n.º 1 b) (vigor 2026-05-19): 7 years for CPLP / EU nationals, 10 others. -/
def leiResidenceYears (cplpOrEu : Bool) : Nat := if cplpOrEu then 7 else 10

/-- Not a finding: five years of legal residence satisfy art. 19 n.º 1 b) and never the Lei. The
Lei prevails and LO 1/2026 art. 4 orders the adaptation of the Regulamento. -/
theorem art19_vs_lei_6_1b (g : Bool) (c : Conduct) (h : clean c = true) :
    art19Eligible 30 false 5 true true c = true ∧ ¬ (leiResidenceYears g ≤ 5) := by
  refine ⟨by simp [art19Eligible, adultOrEmancipated, h], ?_⟩
  cases g <;> simp [leiResidenceYears]

/-- Comparator: Lei 37/1981 [corpo] art. 6 n.º 2 (vigor 2026-05-19): a parent legally resident for at least five years
and the minor enrolled in and attending compulsory schooling (when applicable), cumulatively. -/
def leiArt6n2 (parentLegalSince : Option Date) (request : Date) (schoolingOk : Bool) : Bool :=
  parentLegalSince.any (fun s => atLeastYears s request 5) && schoolingOk

/-- Not a finding: a 10-year-old born in Portugal whose parent became a legal resident a month
before the request qualifies under art. 20 n.º 1 b) and not under the Lei, school attendance
notwithstanding. The Lei prevails and LO 1/2026 art. 4 orders the adaptation of the Regulamento. -/
theorem art20_vs_lei_6_2 :
    art20Eligible 10 true true none true 0 ⟨2027, 2, 1⟩ true ⟨0, false⟩ = true ∧
      leiArt6n2 (some ⟨2027, 1, 1⟩) ⟨2027, 2, 1⟩ true = false := by decide

/-- Comparator: Lei 37/1981 [corpo] art. 6 n.º 1 f) (vigor 2026-05-19): effective prison "superior a 3 anos" for the
listed crimes only (terrorism, violent, organised, against State security, aiding illegal immigration). -/
def leiConvictionBar (effectiveMonths : Nat) (listedCrime : Bool) : Bool := listedCrime && decide (36 < effectiveMonths)

/-- Not a finding: an exact three-year sentence, or a long one for an unlisted crime, bars under the
Regulamento only. The Lei prevails and LO 1/2026 art. 4 orders the adaptation of the Regulamento. -/
theorem conviction_bar_vs_lei :
    noBarringConviction ⟨36, false⟩ = false ∧ leiConvictionBar 36 true = false ∧
      noBarringConviction ⟨120, false⟩ = false ∧ leiConvictionBar 120 false = false := by decide

/-! ## Art. 25: proof of language -/

inductive Cefr | a1 | a2 | b1 | b2 | c1 | c2
  deriving DecidableEq, Repr

def Cefr.rank : Cefr → Nat
  | .a1 => 1 | .a2 => 2 | .b1 => 3 | .b2 => 4 | .c1 => 5 | .c2 => 6

inductive LangProof
  /-- n.º 2 a): school certificate, Portuguese passed in `years` school years -/
  | schoolCert (years : Nat)
  /-- n.º 2 b): public language test -/
  | publicTest
  /-- n.º 2 c): PLE certificate of a recognised centre -/
  | pleCert
  /-- n.º 2 d): certificate of level `l` (IEFP network, Portaria 1262/2009) -/
  | iefpCert (l : Cefr)
  /-- n.º 2 e): Português Língua de Acolhimento certificate of level `l` -/
  | placCert (l : Cefr)
  /-- n.º 2 f): qualification units in Portuguese totalling `hours` -/
  | qualifications (hours : Nat)
  /-- n.º 5: declaration of the Portuguese school attended by the minor -/
  | minorSchoolDeclaration
  /-- n.º 6: test adapted to the person's capacity -/
  | adaptedTest
  /-- n.º 7: school certificate from a country with Portuguese as official language -/
  | cplpSchoolCert
  deriving Repr

structure LangCtx where
  minor : Bool
  completedFirstCyclePT : Bool
  severeHealthOrCertifiedDisability : Bool
  age : Nat
  illiterate : Bool
  schooledInCplp : Bool
  deriving Repr

/-- Source: DL 237-A/2006 [anexo] art. 25 n.º 6 (vigor 2023-10-29). Adapted test for serious health problems or a
certified disability, or for people aged 60 or more who cannot read or write. -/
def art25AdaptedEligible (x : LangCtx) : Bool :=
  x.severeHealthOrCertifiedDisability || (decide (60 ≤ x.age) && x.illiterate)

/-- Source: DL 237-A/2006 [anexo] art. 25 n.º 2 (vigor 2023-10-29). The means of proof: a) at least two school years
of Portuguese, b) and c) test / certificate, d) and e) level A2 or higher, f) at least 100 hours; n.º 5 minor without
the 1st cycle in a Portuguese-curriculum school; n.º 6 adapted test; n.º 7 schooling in a CPLP country. -/
def art25ProofValid (x : LangCtx) : LangProof → Bool
  | .schoolCert y => decide (2 ≤ y)
  | .publicTest | .pleCert => true
  | .iefpCert l | .placCert l => decide (Cefr.a2.rank ≤ l.rank)
  | .qualifications h => decide (100 ≤ h)
  | .minorSchoolDeclaration => x.minor && !x.completedFirstCyclePT
  | .adaptedTest => art25AdaptedEligible x
  | .cplpSchoolCert => x.schooledInCplp

/-- Source: DL 237-A/2006 [anexo] art. 25 n.º 4 (vigor 2023-10-29). Candidates for the test of n.º 2 b) are not younger
than the legal age for completing compulsory schooling (parameter). -/
def art25TestCandidateOk (age compulsoryCompletionAge : Nat) : Bool := decide (compulsoryCompletionAge ≤ age)

/-- Source: DL 237-A/2006 [anexo] art. 25 n.º 9 (vigor 2023-10-29). Knowledge presumed for those who are natural and
national of a country with Portuguese as official language; n.º 8: a certificate found insufficient after the
consultation does not count. -/
def art25LanguageKnown (naturalCplp nationalCplp : Bool) (x : LangCtx) (p : Option LangProof)
    (deemedInsufficient : Bool) : Bool :=
  (naturalCplp && nationalCplp) || (p.any (art25ProofValid x) && !deemedInsufficient)

/-- Comparator: Lei 37/1981 [corpo] art. 6 n.º 10 (vigor 2026-05-19): nationals of CPLP countries are presumed to know
the language, unless the lack of command is manifest. -/
def leiLanguagePresumption (nationalCplp manifestLack : Bool) : Bool := nationalCplp && !manifestLack

/-- Not a finding: a CPLP national born elsewhere is presumed to know Portuguese under the Lei, not
under the Regulamento. The Lei prevails and LO 1/2026 art. 4 orders the adaptation of the
Regulamento. -/
theorem language_presumption_vs_lei (x : LangCtx) :
    art25LanguageKnown false true x none false = false ∧ leiLanguagePresumption true false = true := by
  simp [art25LanguageKnown, leiLanguagePresumption]

/-- The A2 floor: an A1 certificate never suffices, B1 does. -/
theorem art25_a2_floor (x : LangCtx) :
    art25ProofValid x (.iefpCert .a1) = false ∧ art25ProofValid x (.placCert .b1) = true := by
  simp [art25ProofValid, Cefr.rank]

/-! ## Art. 27: naturalisation procedure -/

/-- Source: DL 237-A/2006 [anexo] art. 27 n.º 2 (vigor 2023-10-29). Within 30 days of reception the CRC rejects
liminarily when the elements of art. 18 n.º 4 are missing (a), proof documents are missing (b), or the electronic
filing does not follow the portaria (c). -/
def art27Liminary (missingElements missingDocs badElectronic : Bool) : Bool :=
  missingElements || missingDocs || badElectronic

/-- Last day of the preliminary analysis: 30 working days from reception.

Source: DL 237-A/2006 [anexo] art. 27 n.º 2 (vigor 2023-10-29);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art27AnalysisEnd (received : Nat) : Nat := cpaEnd pt false received 30

/-- Last day to answer the intended liminary rejection (n.º 3) or an unfavourable opinion (n.º
11): 30 working days.

Source: DL 237-A/2006 [anexo] art. 27 n.os 3 e 11 (vigor 2023-10-29);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art27HearingEnd (notified : Nat) : Nat := cpaEnd pt false notified 30

/-- Last day for the PJ, UCFE and AIMA to inform: 30 working days, extendable for justified
reasons "por prazo não superior a 60 dias". R1: the extension adds at most 60 days; R2: the
extended period is at most 60 days.

Source: DL 237-A/2006 [anexo] art. 27 n.º 6 (vigor 2023-10-29);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art27InfoEnd (requested : Nat) (extended readingR1 : Bool) : Nat :=
  cpaEnd pt false requested (if !extended then 30 else if readingR1 then 30 + 60 else 60)

/-- Last day for the opinion: 45 working days from the end of the diligences.

Source: DL 237-A/2006 [anexo] art. 27 n.º 10 (vigor 2023-10-29);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art27OpinionEnd (diligencesDone : Nat) : Nat := cpaEnd pt false diligencesDone 45

inductive Step | liminaryHearing | minister | hearingOnOpinion
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 27 n.ºs 3, 9, 10, 11, 12 (vigor 2023-10-29). Where the file goes: liminary
hearing; with a request for dispensation of documents (art. 26) straight to the minister; after a favourable opinion to
the minister; after an unfavourable one, a 30-day hearing of the applicant first. -/
def art27Next (liminary dispensationRequested favourableOpinion : Bool) : Step :=
  if liminary then .liminaryHearing
  else if dispensationRequested || favourableOpinion then .minister
  else .hearingOnOpinion

/-- Source: DL 237-A/2006 [anexo] art. 27 n.º 15 (vigor 2023-10-29), reading R1: the notification by registered letter
is presumed made on the third business day after registration (day numbers, `biz` the business-day calendar). -/
def art27PresumedR1 (biz : Nat → Bool) (registered : Nat) : Nat :=
  let d := Law.Prazos.addC biz registered 3
  Law.Prazos.roll biz d

/-- Source: DL 237-A/2006 [anexo] art. 27 n.º 15 (vigor 2023-10-29), reading R2: the third day after registration,
moved to the next business day if it is not one. -/
def art27PresumedR2 (biz : Nat → Bool) (registered : Nat) : Nat := Law.Prazos.roll biz (registered + 3)

/-- Source: DL 237-A/2006 [anexo] art. 27 n.º 16 (vigor 2023-10-29). A letter sent to the chosen domicile notifies even
if returned or not delivered (presumed on the same day as n.º 15). -/
def art27NotificationEffective (sentToChosenDomicile _returned : Bool) : Bool := sentToChosenDomicile

theorem art27_n15_R1_fallback_idle (biz : Nat → Bool) (h : Law.Prazos.Adequate biz) (s : Nat) :
    art27PresumedR1 biz s = Law.Prazos.addC biz s 3 :=
  Law.Prazos.roll_self biz _ (Law.Prazos.addC_hit biz h s 2)

theorem art27_n15_R2_le_R1 (biz : Nat → Bool) (h : Law.Prazos.Adequate biz) (s : Nat) :
    art27PresumedR2 biz s ≤ art27PresumedR1 biz s := by
  rw [art27_n15_R1_fallback_idle biz h]
  exact Law.Prazos.firstFrom_le_of biz _ _ _ (Law.Prazos.addC_ge biz s 3) (Law.Prazos.addC_hit biz h s 2)

/-- A letter registered on a Friday (day 2): R1 gives Wednesday (day 7), R2 Monday (day 5), weekends only. -/
theorem art27_n15_friday :
    art27PresumedR1 Law.Prazos.bizW 2 = 7 ∧ art27PresumedR2 Law.Prazos.bizW 2 = 5 := by decide

/-- R1 of art. 27 n.º 6 always allows at least as long as R2. -/
theorem art27_info_readings (r : Nat) :
    art27InfoEnd r true false ≤ art27InfoEnd r true true := by
  have h : (60 : Nat) ≤ 30 + 60 := by decide
  simp only [art27InfoEnd, cpaEnd, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  exact Law.Prazos.roll_mono pt.opn (Law.Prazos.addC_mono_k pt.biz r h)

/-! ## Art. 30-B: consolidation -/

/-- Source: DL 237-A/2006 [anexo] art. 30-B n.ºs 1-2 (vigor 2022-04-15). Good-faith holding for at least 10 years
(120 months), 18 months for minors with birth in the Portuguese civil registry. -/
def art30BMonths (minorRegisteredPT : Bool) : Nat := if minorRegisteredPT then 18 else 120

/-- Source: DL 237-A/2006 [anexo] art. 30-B n.º 4 (vigor 2022-04-15). Good faith is presumed for someone registered or
identified as Portuguese because of an irregularity of the administration itself. -/
def art30BGoodFaith (provenGoodFaith adminIrregularity : Bool) : Bool := provenGoodFaith || adminIrregularity

/-- Source: DL 237-A/2006 [anexo] art. 30-B n.º 1 (vigor 2022-04-15). Consolidation, even if the act or fact of the
attribution or acquisition is contested; n.º 3: declared by the registrar on a written request (input). -/
def art30BConsolidated (provenGoodFaith adminIrregularity minorRegisteredPT : Bool) (start asOf : Date) : Bool :=
  art30BGoodFaith provenGoodFaith adminIrregularity &&
    decide (Law.Prazos.addMonths start (art30BMonths minorRegisteredPT) ≤ asOf)

/-- Comparator: Lei 37/1981 [corpo] art. 12-B n.ºs 1 and 3 (vigor 2026-05-19): 10 years of good-faith holding for all,
not when obtained by fraud. -/
def leiArt12B (goodFaith fraudulent : Bool) (start asOf : Date) : Bool :=
  goodFaith && !fraudulent && atLeastYears start asOf 10

/-- Observation, not a finding: a minor registered in Portugal consolidates after 18 months under
the regulation, not under the Lei, until the regulation is adapted to LO 1/2026. -/
theorem art30B_vs_lei_12B :
    art30BConsolidated true false true ⟨2025, 1, 1⟩ ⟨2026, 7, 1⟩ = true ∧
      leiArt12B true false ⟨2025, 1, 1⟩ ⟨2026, 7, 1⟩ = false := by decide

/-! ## Art. 32: form of the declarations -/

inductive Channel | inPerson | electronic | printedForm | post
  deriving DecidableEq, Repr

/-- Source: DL 237-A/2006 [anexo] art. 32 n.ºs 1-2 (vigor 2022-04-15). In person (n.º 1) always; electronically, on the
approved form delivered in person, or by post to the CRC (n.º 2) except for attribution by inscription of birth. -/
def art32ChannelAllowed (attributionByInscription : Bool) : Channel → Bool
  | .inPerson => true
  | _ => !attributionByInscription

/-- Source: DL 237-A/2006 [anexo] art. 32 n.º 3 (vigor 2022-04-15). Declarations count as made on reception at the CRC;
liminary rejection within 30 days when not on the approved form or omitting its entries (a), without proof documents
(b), without the documents of art. 57 n.º 3 where required (c), or with a non-compliant electronic filing (d). -/
def art32Liminary (formDefect missingDocs missing57 badElectronic : Bool) : Bool :=
  formDefect || missingDocs || missing57 || badElectronic

/-- Source: DL 237-A/2006 [anexo] art. 32 n.º 3 (vigor 2022-04-15). Date on which the declaration counts as made. -/
def art32MadeOn (_lodged receivedAtCRC : Date) : Date := receivedAtCRC

/-- Source: DL 237-A/2006 [anexo] art. 32 n.ºs 4-5 (vigor 2022-04-15). After the 30-day hearing the registrar decides;
if the liminary rejection is upheld the declaration has no effect. -/
def art32Effective (liminaryGround rejectionUpheld : Bool) : Bool := !(liminaryGround && rejectionUpheld)

/-- Last day for the liminary rejection (n.º 3) and for the hearing on it (n.º 4): 30 working days.

Source: DL 237-A/2006 [anexo] art. 32 n.os 3 e 4 (vigor 2022-04-15); DL 237-A/2006 [anexo] art. 41
n.º 9 (vigor 2022-04-15); DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def art32LiminaryEnd (received : Nat) : Nat := cpaEnd pt false received 30

/-! ## Art. 36: proof of statelessness -/

/-- Source: DL 237-A/2006 [anexo] art. 36 n.º 1 (vigor 2022-04-15). Means of proof set by convention, failing that
documents of the authorities of the countries with relevant connections. -/
def art36Proved (conventionApplies conventionProof authorityDocs : Bool) : Bool :=
  if conventionApplies then conventionProof else authorityDocs

/-- Source: DL 237-A/2006 [anexo] art. 36 n.º 2 (vigor 2022-04-15). If the information requested officially from a
country is not delivered after three months, non-acquisition of that country's nationality is presumed. -/
def art36PresumedNotAcquired (requested asOf : Date) (delivered : Bool) : Bool :=
  !delivered && decide (Law.Prazos.addMonths requested 3 < asOf)

theorem art36_three_months :
    art36PresumedNotAcquired ⟨2026, 1, 31⟩ ⟨2026, 4, 30⟩ false = false ∧
      art36PresumedNotAcquired ⟨2026, 1, 31⟩ ⟨2026, 5, 1⟩ false = true := by decide

/-! ## LO 1/2026 deadline for adapting the regulation -/

/-- Comparator: LO 1/2026 [corpo] art. 4 (published 2026-05-18): the Government amends the Regulamento within 90 days
of publication. -/
def lo1_2026Deadline : Date := Date.addDays ⟨2026, 5, 18⟩ 90

theorem lo1_2026_deadline_lapsed : lo1_2026Deadline = ⟨2026, 8, 16⟩ ∧ lo1_2026Deadline < Law.snapshot := by decide

end Law.Acts.DL_237_A_2006.P013
