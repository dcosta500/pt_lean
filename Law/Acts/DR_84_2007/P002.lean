import Law.Common
import Law.Prazos.Counting

/-!
# Decreto Regulamentar n.º 84/2007 (regulation of the Foreigners Act, Lei 23/2007), arts. 42-R to 62 — batch 002

## Formalized
42-R and 42-S (how facts are proved, and the fallback when a database cannot be consulted), 44, 45 and 49 (extension of
stay), 51 (who files, summary rejection, what may not be asked again, 30-day fiction), 53 (file for a temporary residence
permit), 58-A and 58-B (mobility of students and researchers, silence after 30 days), 59 (trafficking victims, reflection
period), 61 (permit without a residence visa, one file per alínea of Lei 23/2007 article 122), 62 (exceptional regime).

## Modelling choices
* A file is a function `doc → Bool`: "the information is in the file", whoever obtained it. Under article 42-A the
  applicant is first excused from handing in what AIMA can consult, so a missing element here is missing information,
  not a missing paper.
* Days are day numbers (`Nat`), counted consecutively. Whether administrative-procedure law counts working days is not
  stated in these articles and is not modelled. Longer periods are in months (one year = 12),
  except as below.
* Matters of judgment or proof are `Bool` inputs. Rules of Lei 23/2007 and DL 176/2003 used for comparison have
  docstrings without a citation line, because other batches own those articles.

## Readings
* 42-R n.º 1 b): "por um período mínimo de três anos" can govern the whole alínea or only the capital-increase branch;
  both are kept (`Alcance`), and `tres_anos_readings` gives the cases where they differ.
* 45 n.º 4: "o período de prorrogação não ultrapasse 90 dias em 180 dias" is read literally (the extension alone); the
  reading that counts the whole stay is stated and compared (`schengen_readings`).
* 49 n.ºs 3, 4 and 6: "ou" joins only the neighbouring alíneas that carry it, so 3 is (a or b) and c and d; 4 is (a or b
  or c) and d and e; 6 is a and (b or c). 62 n.º 1 is a, b, c and (d or e).
* 61 n.º 1 covers every request "nos termos do artigo 122.º", so its list is also needed for n.ºs 21 and 22.
* 61 n.º 18, "2.º e 3.º ciclos": finishing either cycle is enough.
* 61 n.º 27: the last clause is read a contrario: a suspended sentence counts only for the
  listed crimes. «Ultrapassem um ano de prisão»: a year and one day does. Each sentence has its
  whole months and the days beyond them; to add them up a month is taken as 30 days, a choice the
  text does not make.
* "país em que este resida há mais de um ano" (53 n.º 4, 62 n.º 1 b)) is counted from the day the
  residence began to the day of the request, from date to date (DL 47344/1966 [anexo] art. 279 c)):
  from the day after the one on which the year ends.
* The exemption of children under 16 (53 n.º 5) is applied where it is written, to article 53 (and 44 n.º 4 to article 44).
* 62 n.º 2: «por um período superior a um ano» is a year and one day. The text does not say that
  the year is continuous: the input has the whole months and the days beyond them, and the caller
  adds up the periods.

## Findings
* `researcher_silence_window`: depends on the reading. 58-B n.º 2 turns 30 days without opposition
  («Se no prazo de 30 dias a contar da data de apresentação do pedido») into a declaration
  confirming the researcher's residence permit, with opposition grounds taken from the student
  article (91-A n.º 5); Lei 23/2007 article 91-C n.º 6 lets AIMA communicate the decision on that
  request «no prazo máximo de 90 dias».
  - the declaration settles the request: a refusal on days 31 to 90 is timely under the Act and too
    late under the regulation;
  - the declaration is a provisional document for the time of waiting, and 30 days fit within a
    maximum of 90: the request can still be refused under 91-C n.º 8 until day 90. No defect.
* `first_cycle_graduate_gap`: depends on the reading. Lei 23/2007 article 122 n.º 1 p) gives a year
  to look for work to whoever held a permit «para estudo em instituição de ensino superior»; 61 n.º
  18 only accepts proof of a plan of studies «ao nível dos 2.º e 3.º ciclos do ensino superior» or
  of a research project.
  - p) covers every cycle: a licenciatura graduate without a job offer cannot complete the file
    under p), nor under o), which needs a work link;
  - o), which names the «1.º ciclo do ensino superior», is the rule for that cycle, and p) is for
    the others, as the regulation says. No defect.

## Observations (not counted as findings)
* `medical_extension_conflict`: 49 n.º 10 caps visa plus extension at one year, expressly also for
  article 72 n.º 2 of Lei 23/2007, which allows extensions «para além dos limites previstos no
  número anterior» and names the holders of a temporary stay for medical treatment. Not a finding:
  the Act rules the exact case and prevails over the regulation, so the extension beyond one year is
  possible.
* `reflection_period_start`: 59 n.º 2 starts the reflection period with the communication to AIMA.
  Not a finding: Lei 23/2007 article 111 n.º 2 fixes the start of the same period in the three cases
  (the request for cooperation, the victim's statement of will, the flagging as a victim) and
  prevails over the regulation.
* `foreign_record_tension`: 53 n.º 4 asks every applicant without a visa for a foreign criminal
  record, while 61 n.ºs 1 e), 2 and 8 excuse alíneas a), b), c), d), f) and j). Article 61 is the
  special rule and resolves it.
* `n27_vs_art77`: the one-year bar of 61 n.º 27 looks at the sentences imposed, cumulated; Lei 23/2007 article 77 n.º 1 g)
  looks at the penalty frame of each crime. Neither implies the other, so both have to be checked. n.º 27 also speaks of
  crimes "previsto no presente diploma", but the regulation defines none: the wording is that of Lei 23/2007 article 78.
* 42-R states only the full thresholds; the 20 % reduction for low-density areas is in 65-A n.º 9 (`low_density`).
* 58-A n.º 4 sets no number of "períodos sucessivos de 90 dias"; a fifth one passes the 360 days that a student who
  communicated in time may stay (`late_student_periods`). The limits of Lei 23/2007 article 72 still apply.
* 42-S n.º 2 refers to information of "a área governativa da justiça" under alíneas a) and b), but these name only the
  IRN (`justica_not_in_a_b`). 53 n.º 6 refers to n.º 3 of Lei 23/2007 article 77 for public health, which now deals with
  EU restrictive measures. 61 n.º 21 allows filing together with the request "previsto no n.º 3", which is revoked here;
  Lei 23/2007 article 122 n.º 4 shows that the child's request is meant. Neither 42-S nor 61 has a rule of its own for
  alínea s) of article 122 n.º 1 (children in care), which falls under the general list.

## Left out
Article 45 n.ºs 3 and 5 and 61 n.º 3 (revoked); 51 n.ºs 7, 9, 12, 15, 16 and 18 (authentication means, foreign-document regime,
data flow and security, voluntary update, competence); 58-A n.º 3 (reference to article 58); 59 n.º 5 (preferred channel);
61 n.º 26 (no prior extension of stay is needed, so there is no condition to encode).
-/

namespace Law.Acts.DR_84_2007.P002

/-! ## Article 42-R — proof of investment activity -/

/-- Formal requirement on a declaration: article 51 n.º 8 (qualified electronic signature) or n.º 9 (foreign document). -/
inductive Requisito | n8 | n9
  deriving DecidableEq, Repr

inductive EntInv
  | segurancaSocial | aicep | bancoFomento | sociedadeGestora | ani | gepac | entidadeRegistadora
  deriving DecidableEq, Repr

/-- Alíneas of 42-R n.º 1. -/
inductive AlR | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- The kinds of investment that 42-R n.º 1 describes. -/
inductive Investimento
  /-- jobs created and kept -/
  | postos (criadosEMantidos : Nat)
  /-- capital transferred to set up a company -/
  | constituicao (capital : Cents) (sedePT : Bool) (permanentesCriados anos : Nat)
  /-- capital increase of a company already set up -/
  | reforco (capital : Cents) (sedePT : Bool) (permanentesCriados mantidos mantidosPermanentes anos : Nat)
  /-- shares of collective investment undertakings; `investidoPT` out of `investido` is in companies seated in Portugal -/
  | oic (capital : Cents) (naoImobiliario leiPortuguesa : Bool) (maturidadeAnos : Nat) (investidoPT investido : Cents)
  /-- research by institutions of the national scientific and technological system -/
  | investigacao (capital : Cents) (instituicaoDoSistema : Bool)
  /-- artistic production or national cultural heritage -/
  | cultura (capital : Cents)
  /-- acquisition of securities, in a centralised system or not -/
  | valoresMobiliarios
  deriving Repr

/-- Scope of "e por um período mínimo de três anos" in alínea b). -/
inductive Alcance | todaAAlinea | soReforco
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 42-R n.º 1 (vigor 1900-01-01). Which alínea, if any, an investment falls under:
a) at least 10 jobs; b) 500 000 € into a company seated in Portugal, with five new permanent jobs, or (capital increase)
at least 5 new permanent jobs or 10 kept of which 5 permanent, and three years; c) 500 000 € in non-real-estate funds
under Portuguese law with at least five years of maturity and 60 % in companies seated in Portugal; d) 500 000 € in
research; e) 250 000 € in culture; f) securities (no amount stated). -/
def alineaR (r : Alcance) : Investimento → Option AlR
  | .postos n => if 10 ≤ n then some .a else none
  | .constituicao k sede perm anos =>
    if 50000000 ≤ k ∧ sede = true ∧ 5 ≤ perm ∧ (r = .todaAAlinea → 3 ≤ anos) then some .b else none
  | .reforco k sede perm mant mantPerm anos =>
    if 50000000 ≤ k ∧ sede = true ∧ (5 ≤ perm ∨ (10 ≤ mant ∧ 5 ≤ mantPerm)) ∧ 3 ≤ anos then some .b else none
  | .oic k naoImob leiPT mat pt tot =>
    if 50000000 ≤ k ∧ naoImob = true ∧ leiPT = true ∧ 5 ≤ mat ∧ 60 * tot ≤ 100 * pt then some .c else none
  | .investigacao k sist => if 50000000 ≤ k ∧ sist = true then some .d else none
  | .cultura k => if 25000000 ≤ k then some .e else none
  | .valoresMobiliarios => some .f

/-- The two readings of the three years differ exactly for a newly founded company that meets the capital and job
conditions but has not kept them for three years. -/
theorem tres_anos_readings (i : Investimento) :
    alineaR .todaAAlinea i ≠ alineaR .soReforco i ↔
      ∃ k perm anos, i = .constituicao k true perm anos ∧ 50000000 ≤ k ∧ 5 ≤ perm ∧ anos < 3 := by
  cases i with
  | constituicao k sede perm anos =>
    cases sede
    · simp [alineaR]
    · by_cases h1 : 50000000 ≤ k <;> by_cases h2 : 5 ≤ perm <;> by_cases h3 : 3 ≤ anos <;>
        simp [alineaR, h1, h2, h3]
      all_goals first | omega | exact ⟨k, perm, anos, ⟨rfl, rfl, rfl⟩, h1, h2, by omega⟩
  | _ => simp [alineaR]

/-- Means of proof of investment. -/
inductive MeioR
  | consulta (e : EntInv)
  | declaracao (e : EntInv) (r : Requisito)
  deriving DecidableEq, Repr

/-- Entities that 42-R n.º 1 identifies in each alínea. -/
def entidadesR : AlR → List EntInv
  | .a => [.segurancaSocial]
  | .b => [.aicep]
  | .c => [.bancoFomento, .sociedadeGestora]
  | .d => [.ani]
  | .e => [.gepac]
  | .f => [.entidadeRegistadora]

/-- "n.os 8 ou 9 do artigo 51.º, consoante o caso": n.º 9 is for documents issued abroad. -/
def consoante (passadoNoEstrangeiro : Bool) : Requisito := if passadoNoEstrangeiro then .n9 else .n8

/-- Source: DR 84/2007 [corpo] art. 42-R n.ºs 1 and 2 (vigor 1900-01-01). Means of proof by alínea. n.º 1: consultation
of the entity's database; in c) also a declaration of the managing company; in f) only a declaration of the registering
entity. n.º 2: when the information cannot be reached that way, a declaration of the entities identified there, always
under article 51 n.º 8. -/
def meiosR (al : AlR) (acessivelPeloN1 passadoNoEstrangeiro : Bool) : List MeioR :=
  if acessivelPeloN1 then
    match al with
    | .c => [.consulta .bancoFomento, .declaracao .sociedadeGestora (consoante passadoNoEstrangeiro)]
    | .f => [.declaracao .entidadeRegistadora (consoante passadoNoEstrangeiro)]
    | al => (entidadesR al).map .consulta
  else (entidadesR al).map (.declaracao · .n8)

/-- The fallback of n.º 2 adds a route for every alínea except f), where for a Portuguese document it is the route that
has just failed. -/
theorem fallback_empty_only_for_f (al : AlR) : meiosR al false false = meiosR al true false ↔ al = .f := by
  cases al <;> decide

/-- Article 65-A n.º 9 (same regulation) and Lei 23/2007 article 3 n.º 2: in low-density areas the minimum for jobs,
research and culture may be 20 % lower. Amounts in the unit of the minimum (jobs or cents). -/
def minimoReduzido (minimo : Int) (baixaDensidade : Bool) (x : Int) : Prop :=
  if baixaDensidade then 80 * minimo ≤ 100 * x else minimo ≤ x

/-- 8 or 9 jobs in a low-density area are a qualifying investment that 42-R n.º 1 a) does not describe. -/
theorem low_density (n : Nat) (r : Alcance) :
    (minimoReduzido 10 true n ∧ alineaR r (.postos n) = none) ↔ n = 8 ∨ n = 9 := by
  simp [minimoReduzido, alineaR]; omega

/-! ## Article 42-S — proof of the situations that excuse a residence visa -/

inductive Ent
  | irn | aima | igefe | ucfe | justica | sns | defesa | negociosEstrangeiros | act | ensinoSuperior | ciencia
  deriving DecidableEq, Repr

/-- Alíneas of 42-S n.º 1 (the statute has no k). -/
inductive AlS | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q
  deriving DecidableEq, Repr

/-- Situations described in 42-S n.º 1. Ages and periods are in years. -/
inductive Situacao
  | menorFilhoDeTitular (nascidoPT : Bool)
  | menorNascidoPT (permaneceu frequentaEnsino : Bool)
  /-- adult child of a permit holder, habitually resident since the given age -/
  | maiorFilhoDeTitular (residenteDesdeIdade : Nat)
  /-- adult born in Portugal: never left, or has stayed since the given age -/
  | maiorNascidoPT (nuncaAusente : Bool) (permaneceDesdeIdade : Nat)
  | menorSujeitoATutela
  | protecaoInternacionalCessada
  | doencaProlongadaQueObstaAoRetorno
  | servicoMilitarEfetivo
  | perdeuNacionalidade (anosEmPT : Nat)
  | direitoDeResidenciaCaducado (ausentouSe : Bool)
  /-- diplomatic or consular agent, or dependent spouse, ascendant or descendant -/
  | diplomataOuFamiliar (anosAcreditado : Nat)
  /-- victim of a labour or social-security administrative offence -/
  | vitimaInfracaoLaboral (graveOuMuitoGrave : Bool)
  | beneficiouAutorizacaoVitima
  /-- held a secondary or first-cycle student permit, finished, wants to work -/
  | estudanteQuerTrabalhar (concluiu : Bool)
  /-- held a higher-education or research permit, finished, wants up to one year to look for work or set up a firm -/
  | procuraTrabalho (concluiu : Bool)
  | vistoInvestigacaoOuAltamenteQualificada
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 42-S n.º 1 (vigor 1900-01-01). The alínea a situation falls under, with its
numeric conditions: resident "desde os 10 anos de idade" (c), since an age below 10 (d), the last 15 years (i),
accredited for at least three years (l). -/
def alineaS : Situacao → Option AlS
  | .menorFilhoDeTitular nasc => if nasc then some .a else none
  | .menorNascidoPT perm freq => if perm && freq then some .b else none
  | .maiorFilhoDeTitular i => if i ≤ 10 then some .c else none
  | .maiorNascidoPT nunca i => if nunca = true ∨ i < 10 then some .d else none
  | .menorSujeitoATutela => some .e
  | .protecaoInternacionalCessada => some .f
  | .doencaProlongadaQueObstaAoRetorno => some .g
  | .servicoMilitarEfetivo => some .h
  | .perdeuNacionalidade n => if 15 ≤ n then some .i else none
  | .direitoDeResidenciaCaducado aus => if aus then none else some .j
  | .diplomataOuFamiliar n => if 3 ≤ n then some .l else none
  | .vitimaInfracaoLaboral g => if g then some .m else none
  | .beneficiouAutorizacaoVitima => some .n
  | .estudanteQuerTrabalhar c => if c then some .o else none
  | .procuraTrabalho c => if c then some .p else none
  | .vistoInvestigacaoOuAltamenteQualificada => some .q

/-- Source: DR 84/2007 [corpo] art. 42-S n.º 1 a) to q) (vigor 1900-01-01). Entities whose databases are consulted. -/
def entidadesS : AlS → List Ent
  | .a => [.irn, .aima]
  | .b => [.irn, .igefe]
  | .c | .d => [.aima, .igefe, .ucfe]
  | .e => [.justica]
  | .f | .n => [.aima]
  | .g => [.sns]
  | .h => [.defesa]
  | .i => [.irn, .aima]
  | .j => [.aima, .ucfe]
  | .l => [.negociosEstrangeiros]
  | .m => [.act]
  | .o => [.aima, .igefe, .ensinoSuperior]
  | .p | .q => [.aima, .ciencia, .ensinoSuperior]

inductive Via
  | consulta (e : Ent)
  /-- certificate, or its access code -/
  | certidaoOuCodigo
  | declaracao (e : Ent)
  | declaracaoOutroProgenitor
  | documentacaoIdonea
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 42-S n.ºs 1, 2, 3 and 6 (vigor 1900-01-01). Routes of proof, in order, for the
information held by entity `e` under alínea `al`; each applies when the one before it fails. After the database: a
certificate or access code for IRN or justice information under a) and b) (n.º 2); otherwise a declaration of the entity
(n.º 3), followed, for the loss of nationality of alínea i), by a certificate or access code (n.º 6). -/
def vias (al : AlS) (e : Ent) (perdaDeNacionalidade : Bool) : List Via :=
  if e ∈ entidadesS al then
    .consulta e ::
      (if (al = .a ∨ al = .b) ∧ (e = .irn ∨ e = .justica) then [.certidaoOuCodigo]
       else .declaracao e :: (if al = .i ∧ perdaDeNacionalidade = true then [.certidaoOuCodigo] else []))
  else []

/-- Source: DR 84/2007 [corpo] art. 42-S n.ºs 4 and 5 (vigor 1900-01-01). Routes, in order, to prove that a foreigner
exercises parental responsibilities and supports minor children who are resident or Portuguese: justice databases; a
declaration of the other parent; if that is impossible, suitable documentation. -/
def viasResponsabilidadesParentais : List Via :=
  [.consulta .justica, .declaracaoOutroProgenitor, .documentacaoIdonea]

/-- Source: DR 84/2007 [corpo] art. 42-S n.ºs 3 and 5 (vigor 1900-01-01). Formal requirement of each route. -/
def requisitoVia : Via → Option Requisito
  | .consulta _ | .certidaoOuCodigo => none
  | .declaracao _ | .declaracaoOutroProgenitor => some .n8
  | .documentacaoIdonea => some .n9

/-- The words "ou da área governativa da justiça" in n.º 2 have no case of their own: neither a) nor b) names it. -/
theorem justica_not_in_a_b : Ent.justica ∉ entidadesS .a ∧ Ent.justica ∉ entidadesS .b := by decide

/-! ## Article 44 — documents for an extension of stay -/

inductive Doc44
  | documentoViagem | meiosSubsistencia | alojamento | registoCriminalPT | tituloRegresso | vinculoFamiliar
  deriving DecidableEq, Repr

structure Pedido44 where
  idade : Nat
  /-- length of the stay requested, in days -/
  dias : Nat
  /-- visa of Lei 23/2007 article 54 n.º 1 a) or g): medical treatment, or accompanying a relative in treatment -/
  tratamentoOuAcompanhante : Bool
  visitaFamiliar : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 44 n.ºs 1 and 4 (vigor 2024-01-18). Elements required: travel document, means and
lodging always; Portuguese criminal record if the stay requested is over 90 days and the person is not under 16; return
ticket unless the visa is one of the two medical ones or the stay is over 90 days; family tie for a family visit. -/
def exige44 (p : Pedido44) : Doc44 → Bool
  | .documentoViagem | .meiosSubsistencia | .alojamento => true
  | .registoCriminalPT => decide (90 < p.dias) && !decide (p.idade < 16)
  | .tituloRegresso => !(p.tratamentoOuAcompanhante || decide (90 < p.dias))
  | .vinculoFamiliar => p.visitaFamiliar

/-- Source: DR 84/2007 [corpo] art. 44 n.ºs 2 and 3 (vigor 2024-01-18). Whether a required element is met: in the file;
or already in AIMA's electronic workflow and still valid (n.º 3); or, for the return ticket in duly proved and documented
situations, a booking that shows the return date (n.º 2). -/
def cumpre44 (naFile jaIntegradoEValido : Doc44 → Bool) (situacaoComprovada reservaComData : Bool) (d : Doc44) : Bool :=
  naFile d || jaIntegradoEValido d || (d == .tituloRegresso && situacaoComprovada && reservaComData)

/-- From age 16 and outside the medical visas, 90 days switches one requirement for the other: exactly one of criminal
record and return ticket is asked. Under 16, a stay over 90 days needs neither. -/
theorem record_or_ticket (p : Pedido44) (h : p.tratamentoOuAcompanhante = false) :
    (exige44 p .registoCriminalPT = !exige44 p .tituloRegresso) ↔ 16 ≤ p.idade ∨ p.dias ≤ 90 := by
  simp only [exige44, h]
  by_cases h1 : 90 < p.dias <;> by_cases h2 : p.idade < 16 <;> simp [h1, h2] <;> omega

/-! ## Article 45 — when the extension is granted -/

structure Caso45 where
  /-- request under Lei 23/2007 article 56 n.º 4, 71 n.º 1 or 71-A -/
  pedidoN1 : Bool
  condicoesDeAdmissaoMantidas : Bool
  entradaRegular : Bool
  factoNovoPosterior : Bool
  razoesAtendiveis : Bool
  /-- filed and documented as article 44 requires -/
  instruidoNosTermosDoArtigo44 : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 45 n.ºs 1 and 2 (vigor 2024-01-18). Grant of the extension: the conditions of
admission still hold (n.º 1), or a new fact arose after a regular entry and acceptable personal or professional reasons
are invoked in a request documented under the preceding article (n.º 2). -/
def concede45 (c : Caso45) : Bool :=
  (c.pedidoN1 && c.condicoesDeAdmissaoMantidas) ||
  (c.entradaRegular && c.factoNovoPosterior && c.razoesAtendiveis && c.instruidoNosTermosDoArtigo44)

/-- Source: DR 84/2007 [corpo] art. 45 n.º 4 (vigor 2024-01-18). A Schengen visa may be extended (stay or validity) only
for the holder of a uniform visa whose validity is below the limit of the Schengen Convention for that kind of visa
(`limite`, not in this text), and if the extension is at most 90 days in 180. -/
def schengenProrrogavel (uniforme : Bool) (validade limite prorrogacaoEm180 : Nat) : Prop :=
  uniforme = true ∧ validade < limite ∧ prorrogacaoEm180 ≤ 90

/-- Other reading: the stay already made in the 180 days counts towards the 90. -/
def schengenProrrogavelTotal (uniforme : Bool) (validade limite estadaEm180 prorrogacaoEm180 : Nat) : Prop :=
  uniforme = true ∧ validade < limite ∧ estadaEm180 + prorrogacaoEm180 ≤ 90

/-- The literal reading accepts extensions that the total-stay reading refuses, exactly when stay plus extension exceeds
90 days although the extension alone does not. -/
theorem schengen_readings (u : Bool) (v l e p : Nat) :
    (schengenProrrogavel u v l p ∧ ¬ schengenProrrogavelTotal u v l e p) ↔
      u = true ∧ v < l ∧ p ≤ 90 ∧ 90 < e + p := by
  unfold schengenProrrogavel schengenProrrogavelTotal; constructor
  · rintro ⟨⟨h1, h2, h3⟩, h4⟩; exact ⟨h1, h2, h3, Nat.lt_of_not_le fun h => h4 ⟨h1, h2, h⟩⟩
  · rintro ⟨h1, h2, h3, h4⟩; exact ⟨⟨h1, h2, h3⟩, fun h => by omega⟩

/-! ## Article 49 — extension for holders of a temporary-stay visa -/

inductive Doc49
  -- n.º 1
  | continuaEmTratamento | internamentoOuAmbulatorioAssegurado | inscritoEmListaOuCirurgia
  -- n.º 2
  | pressupostosDoVistoMantidos
  -- n.ºs 3 and 4
  | vinculoLaboral | sociedadeOuPrestacaoServicos | atividadeIndependente | bolsaInvestigacao
  | protecaoNaDoenca | inscricaoFiscalEContributiva
  -- n.º 5
  | atividadeDesportivaPelaFederacao | clubeAssumeAlojamentoSaudeERepatriamento
  -- n.º 6
  | matriculaEFrequencia | acolhimentoPorFamilia | alojamento
  -- n.ºs 7 and 8
  | frequenciaDoEstagio | idadeMinimaDaPortaria | continuidadeDoVoluntariado
  deriving DecidableEq, Repr

/-- Purposes for which article 49 lists specific documents. -/
inductive Fim49
  | tratamentoMedico | transferenciaTrabalhadores | atividadeProfissional | investigacaoOuAltamenteQualificada
  | desportoAmador
  /-- study programme or student exchange of the given length -/
  | estudo (meses : Nat)
  | estagio | voluntariado
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 49 n.ºs 1 to 8 (vigor 2024-01-18). Whether the specific documents are complete;
`none` when no number covers the case (n.º 6 is only for programmes "de duração inferior a um ano"). `fiscalAplicavel`:
tax registration and social-security standing are needed "quando aplicável" (n.ºs 3 d) and 4 e)). -/
def completo49 (fiscalAplicavel : Bool) (d : Doc49 → Bool) : Fim49 → Option Bool
  | .tratamentoMedico =>
    some (d .continuaEmTratamento && (d .internamentoOuAmbulatorioAssegurado || d .inscritoEmListaOuCirurgia))
  | .transferenciaTrabalhadores => some (d .pressupostosDoVistoMantidos)
  | .atividadeProfissional =>
    some ((d .vinculoLaboral || d .sociedadeOuPrestacaoServicos) && d .protecaoNaDoenca &&
      (!fiscalAplicavel || d .inscricaoFiscalEContributiva))
  | .investigacaoOuAltamenteQualificada =>
    some ((d .vinculoLaboral || d .atividadeIndependente || d .bolsaInvestigacao) && d .protecaoNaDoenca &&
      (!fiscalAplicavel || d .inscricaoFiscalEContributiva))
  | .desportoAmador => some (d .atividadeDesportivaPelaFederacao && d .clubeAssumeAlojamentoSaudeERepatriamento)
  | .estudo m =>
    if m < 12 then some (d .matriculaEFrequencia && (d .acolhimentoPorFamilia || d .alojamento)) else none
  | .estagio => some (d .frequenciaDoEstagio)
  | .voluntariado => some (d .idadeMinimaDaPortaria && d .continuidadeDoVoluntariado)

/-- Lei 23/2007 article 54 n.º 1 f): the visa is for study programmes "de duração igual ou inferior a um ano". -/
def vistoEstudoAdmite (meses : Nat) : Prop := meses ≤ 12

/-- A programme of exactly one year can get the visa but has no document list for the extension. -/
theorem one_year_programme (fa : Bool) (d : Doc49 → Bool) (m : Nat) :
    (vistoEstudoAdmite m ∧ completo49 fa d (.estudo m) = none) ↔ m = 12 := by
  simp [vistoEstudoAdmite, completo49]; omega

inductive Decisao | deferida | indeferida
  deriving DecidableEq, Repr

/-- Who is being accompanied. -/
inductive Acompanhado
  /-- person in medical treatment (n.º 9) -/
  | emTratamento
  /-- relative who holds a temporary-stay visa (n.º 11) -/
  | titularDeVistoEstadaTemporaria
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 49 n.ºs 9 and 11 (vigor 2024-01-18). The companion's extension is decided "em
consonância com a adotada quanto ao cidadão acompanhado": the same outcome, in both cases. -/
def decisaoAcompanhante (_ : Acompanhado) (doAcompanhado : Decisao) : Decisao := doAcompanhado

/-- Source: DR 84/2007 [corpo] art. 49 n.º 10 (vigor 2024-01-18). The validity of the temporary-stay visa, including its
extension, may not exceed one year. Months. -/
def respeita49n10 (visto prorrogacao : Nat) : Prop := visto + prorrogacao ≤ 12

/-- Lei 23/2007 article 72 n.º 1 e) and n.º 2: the extension may be up to one year, and beyond that limit while a
residence permit is pending or in duly justified cases, namely medical treatment and those who accompany the patient. -/
def lei72 (casoDoN2 : Bool) (prorrogacao : Nat) : Prop := prorrogacao ≤ 12 ∨ casoDoN2 = true

/-- Not a finding, since the Act prevails over the regulation. Every extension that only n.º 2 of
article 72 allows (over a year) breaks the cap of 49 n.º 10, whatever the length of the visa; and in
an n.º 2 case the Act allows all the extensions the cap forbids. -/
theorem medical_extension_conflict (v p : Nat) :
    (lei72 true p ∧ ¬ lei72 false p → ¬ respeita49n10 v p) ∧
    ((lei72 true p ∧ ¬ respeita49n10 v p) ↔ 12 < v + p) := by
  simp [lei72, respeita49n10]; omega

/-! ## Article 51 — filing the request -/

inductive TipoPedido
  | concessaoAR | renovacaoAR | prorrogacaoPermanencia | comunicacaoMobilidade
  deriving DecidableEq, Repr

/-- Purpose of the request. -/
inductive Objeto
  | trabalhoSubordinado | deslocalizacaoEmpresa | transferenciaDentroDaEmpresa
  | docencia | altamenteQualificada | cultural
  | estudo | investigacao | estagio | voluntariado
  | reagrupamentoFamiliar
  | outro
  deriving DecidableEq, Repr

inductive Apresentante
  | proprio
  | representanteLegal
  | empregador
  /-- research centre, higher-education institution or other body that hosts the activity (d) -/
  | entidadeQueAcolheAtividade
  /-- school, training body or other entity (e) -/
  | estabelecimentoDeEnsinoOuOutra
  /-- resident who wants to be joined by the family (f, first part) -/
  | residenteReagrupante
  /-- relative (f, second part): entered legally, and depends on or lives with the holder of a valid permit -/
  | membroDaFamilia (entrouLegalmente dependeOuCoabita titularComARValida : Bool)
  /-- lawyer, trainee lawyer or solicitador, outside a forensic mandate, under the protocol with AIMA (n.º 5) -/
  | profissionalForense (nosTermosDoProtocolo : Bool)
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 51 n.º 4 (vigor 2024-01-18). The list of who may file covers the grant and renewal of
permits, extensions of stay, and mobility communications of students, researchers, intra-company transferees and highly
qualified subordinate workers. -/
def abrangido51 (t : TipoPedido) (o : Objeto) : Bool :=
  match t with
  | .comunicacaoMobilidade =>
    o == .estudo || o == .investigacao || o == .transferenciaDentroDaEmpresa || o == .altamenteQualificada
  | _ => true

/-- Source: DR 84/2007 [corpo] art. 51 n.ºs 3 and 5 (vigor 2024-01-18). Who may file, by purpose. `incapaz`: the
applicant is a minor or an accompanied adult. -/
def podeApresentar (t : TipoPedido) (o : Objeto) (incapaz : Bool) (a : Apresentante) : Bool :=
  abrangido51 t o &&
  match a with
  | .proprio => !incapaz
  | .representanteLegal => incapaz
  | .empregador => o == .trabalhoSubordinado || o == .deslocalizacaoEmpresa || o == .transferenciaDentroDaEmpresa
  | .entidadeQueAcolheAtividade => o == .docencia || o == .altamenteQualificada || o == .cultural
  | .estabelecimentoDeEnsinoOuOutra => o == .estudo || o == .investigacao || o == .estagio || o == .voluntariado
  | .residenteReagrupante => o == .reagrupamentoFamiliar
  | .membroDaFamilia ent dep tit => o == .reagrupamentoFamiliar && ent && dep && tit
  | .profissionalForense prot => prot

/-- Source: DR 84/2007 [corpo] art. 51 n.º 8 (vigor 2024-01-18). Filing under alíneas b) to f) of n.º 3 needs a qualified
electronic signature (and, when legally possible, a certificate of professional attributes); filing in person by the
applicant, alínea a), does not, and n.º 8 does not mention the professionals of n.º 5. -/
def exigeAssinaturaQualificada : Apresentante → Bool
  | .proprio | .profissionalForense _ => false
  | _ => true

inductive Canal
  /-- digital platform through the single services portal; the preferred one (n.º 1) -/
  | plataforma
  | presencial
  | digitalAssistido
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 51 n.ºs 1 and 2 (vigor 2024-01-18). Channels: the platform "preferencialmente"; in
person or by assisted digital service at the places published by AIMA under the protocol. -/
def canalAdmitido (localDivulgadoPelaAIMA : Bool) : Canal → Bool
  | .plataforma => true
  | .presencial | .digitalAssistido => localDivulgadoPelaAIMA

/-- Source: DR 84/2007 [corpo] art. 51 n.º 10 (vigor 2024-01-18). Summary rejection: the content is unintelligible, or the
applicant is a minor or accompanied adult and no legal representative signed the request. -/
def indeferimentoLiminar (ininteligivel incapaz subscritoPorRepresentante : Bool) : Bool :=
  ininteligivel || (incapaz && !subscritoPorRepresentante)

/-- What AIMA already knows about a required element. -/
structure Elemento where
  /-- proved when the visa that allowed entry, or the permit to be renewed, was granted -/
  comprovadoNoVistoOuTitulo : Bool
  inalterado : Bool
  integradoNoSII : Bool
  /-- handed in and validated before -/
  apresentadoEValidado : Bool
  /-- no longer valid only because time passed -/
  invalidoPorDecursoDoTempo : Bool
  imputavelAoRequerente : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 51 n.ºs 11 and 17 (vigor 2024-01-18). AIMA may not ask for an element that was proved
for the visa or the previous permit, is unchanged and is in its system (n.º 11), nor for one already handed in and
validated that expired by the passage of time through no fault of the applicant (n.º 17). -/
def podeExigir (e : Elemento) : Bool :=
  !(e.comprovadoNoVistoOuTitulo && e.inalterado && e.integradoNoSII) &&
  !(e.apresentadoEValidado && e.invalidoPorDecursoDoTempo && !e.imputavelAoRequerente)

/-- Source: DR 84/2007 [corpo] art. 51 n.º 13 (vigor 2024-01-18). The request is refused when an element that may be
required is missing. The list pairs each required element with whether it is in the file. -/
def recusaPorInstrucao (elementos : List (Elemento × Bool)) : Bool :=
  elementos.any fun (e, presente) => podeExigir e && !presente

/-- Source: DR 84/2007 [corpo] art. 51 n.º 14 (vigor 2024-01-18). Biometric data are collected only when fingerprints from
the visa file or from a database open to AIMA cannot be used; the collected data are deleted if the request is refused.
Returns (collect, keep after the decision). -/
def biometria (dadosReutilizaveis : Bool) (d : Decisao) : Bool × Bool :=
  (!dadosReutilizaveis, !dadosReutilizaveis && d == .deferida)

/-- Request of the person who exercises parental responsibilities or has custody of the child. -/
structure PedidoDoAdulto where
  /-- day number on which it was filed -/
  dia : Nat
  /-- grant or renewal of a residence permit (Lei 23/2007); false for an asylum request (Lei 27/2008) -/
  autorizacaoDeResidencia : Bool
  pendente : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 51 n.º 19 (vigor 2024-01-18). For DL 176/2003 article 7 n.º 5 (family allowance and
social-security number of foreign children), a residence-permit request of the person in charge of the child that is
pending at AIMA is taken to have been filed more than 30 days ago. Otherwise the real date counts. -/
def formuladoHaMaisDe30Dias (p : PedidoDoAdulto) (hoje : Nat) : Prop :=
  (p.autorizacaoDeResidencia = true ∧ p.pendente = true) ∨ p.dia + 30 < hoje

/-- The fiction removes the 30-day wait of DL 176/2003 for residence permits but not for asylum, where the child still
waits until day 31; and it stops with the decision, so a decision within 30 days brings the wait back. -/
theorem child_wait (dia hoje : Nat) (h : dia ≤ hoje) :
    formuladoHaMaisDe30Dias ⟨dia, true, true⟩ hoje ∧
    (formuladoHaMaisDe30Dias ⟨dia, false, true⟩ hoje ↔ 31 ≤ hoje - dia) ∧
    (formuladoHaMaisDe30Dias ⟨dia, true, false⟩ hoje ↔ 31 ≤ hoje - dia) := by
  simp [formuladoHaMaisDe30Dias]; omega

/-! ## Article 53 — file for a temporary residence permit -/

/-- A foreign criminal record and the country it comes from. -/
structure RegistoEstrangeiro where
  paisDeNacionalidade : Bool
  /-- the applicant lives in that country since this day; `none`, does not live there -/
  resideDesde : Option Date
  /-- the day of the request -/
  hoje : Date
  deriving Repr

/-- Country of nationality, or country where the applicant has lived for more than a year (wording shared by 53 n.º 4,
58-A n.º 1 b) and 62 n.º 1 b)). -/
def registoAceite : Option RegistoEstrangeiro → Bool
  | none => false
  | some r => r.paisDeNacionalidade ||
      r.resideDesde.any fun d => decide (Law.Prazos.addMonths d 12 < r.hoje)

/-- Living there since 10 January 2025: accepted from 11 January 2026 on. -/
example : [10, 11].map (fun d =>
    registoAceite (some ⟨false, some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩⟩)) = [false, true] := by decide

structure Requerente53 where
  idade : Nat
  /-- the request relies on a family tie -/
  invocaLacoFamiliar : Bool
  /-- profession subject to special qualifications in Portugal -/
  profissaoRegulamentada : Bool
  segurancaSocialAplicavel : Bool
  /-- request under a rule that excuses the residence visa -/
  dispensaDeVisto : Bool
  deriving Repr

inductive Doc53
  | documentoViagem | meiosSubsistencia | alojamento | lacoFamiliar | qualificacoesProfissionais | registoCriminalPT
  | inscricaoFiscal | inscricaoSegurancaSocial | registoCriminalEstrangeiro
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 53 n.ºs 1, 2, 4 and 5 (vigor 2024-01-18). Elements of the file. Criminal records are
not asked from children under 16; the foreign one is asked only when the permit is sought without a visa. (n.º 3: in case
of doubt AIMA may also ask for proof of the family tie.) -/
def exige53 (r : Requerente53) : Doc53 → Bool
  | .documentoViagem | .meiosSubsistencia | .alojamento | .inscricaoFiscal => true
  | .lacoFamiliar => r.invocaLacoFamiliar
  | .qualificacoesProfissionais => r.profissaoRegulamentada
  | .registoCriminalPT => decide (16 ≤ r.idade)
  | .inscricaoSegurancaSocial => r.segurancaSocialAplicavel
  | .registoCriminalEstrangeiro => r.dispensaDeVisto && decide (16 ≤ r.idade)

def todos53 : List Doc53 :=
  [.documentoViagem, .meiosSubsistencia, .alojamento, .lacoFamiliar, .qualificacoesProfissionais, .registoCriminalPT,
   .inscricaoFiscal, .inscricaoSegurancaSocial, .registoCriminalEstrangeiro]

/-- Source: DR 84/2007 [corpo] art. 53 n.ºs 1 to 5 (vigor 2024-01-18). The file is complete when every required element is
there; the foreign record must come from the country of nationality or of more than one year's residence. -/
def completo53 (r : Requerente53) (d : Doc53 → Bool) (estrangeiro : Option RegistoEstrangeiro) : Bool :=
  todos53.all fun x => !exige53 r x || (if x = .registoCriminalEstrangeiro then registoAceite estrangeiro else d x)

/-- Source: DR 84/2007 [corpo] art. 53 n.º 6 (vigor 2024-01-18). Refusal for public-health reasons follows the rules of
Lei 23/2007 article 77: only for diseases defined in the applicable WHO instruments, or other contagious infectious or
parasitic diseases under protection measures in Portugal. -/
def recusaPorSaudePublica (doencaDefinidaPelaOMS contagiosaComMedidasEmPT : Bool) : Bool :=
  doencaDefinidaPelaOMS || contagiosaComMedidasEmPT

/-! ## Articles 58-A and 58-B — mobility of students and researchers -/

structure Ficheiro58A where
  documentoViagem : Bool
  /-- permit issued by the Member State of residence -/
  autorizacaoDoEstadoMembro : Bool
  registo : Option RegistoEstrangeiro
  protecaoNaDoenca : Bool
  meiosSubsistencia : Bool
  /-- admission under an EU mobility programme or an agreement with the home institution -/
  admissaoEmInstituicao : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 58-A n.º 1 (vigor 2024-01-18). Elements that accompany the mobility communication. -/
def completo58A (f : Ficheiro58A) : Bool :=
  f.documentoViagem && f.autorizacaoDoEstadoMembro && registoAceite f.registo && f.protecaoNaDoenca &&
  f.meiosSubsistencia && f.admissaoEmInstituicao

/-- `oposicao`: day on which AIMA communicated its written opposition, if it did. In time means within 30 days of `inicio`. -/
def oposicaoEmTempo (inicio : Nat) (oposicao : Option Nat) : Prop := ∃ o, oposicao = some o ∧ o ≤ inicio + 30

/-- Source: DR 84/2007 [corpo] art. 58-A n.º 2 (vigor 2024-01-18). On day `hoje` the declaration confirming that the
student may stay to study is due: 30 days have passed since the communication without a written opposition of AIMA. -/
def declaracaoEstudanteDevida (comunicacao : Nat) (oposicao : Option Nat) (hoje : Nat) : Prop :=
  comunicacao + 30 < hoje ∧ ¬ oposicaoEmTempo comunicacao oposicao

/-- Source: DR 84/2007 [corpo] art. 58-A n.º 4 (vigor 2024-01-18). A mobile student who did not communicate in the legal
time and hands in the documents of n.º 1 has the stay extended by successive periods of 90 days: total days after `n`
periods. The regulation sets no maximum `n`. -/
def prorrogacaoEstudanteTardio (comunicouNoPrazo : Bool) (f : Ficheiro58A) (n : Nat) : Option Nat :=
  if !comunicouNoPrazo && completo58A f then some (90 * n) else none

/-- Lei 23/2007 article 91-A n.º 1 allows at most 360 days to the student who communicates in time. The late student
passes that figure from the fifth period on. -/
theorem late_student_periods (f : Ficheiro58A) (h : completo58A f = true) (n : Nat) :
    (∃ t, prorrogacaoEstudanteTardio false f n = some t ∧ 360 < t) ↔ 5 ≤ n := by
  simp [prorrogacaoEstudanteTardio, h]; omega

/-- Source: DR 84/2007 [corpo] art. 58-B n.º 1 (vigor 2024-01-18). The long-term mobility request of a researcher is
documented as in article 53 and as in article 54 (proof of the work link, an input here). -/
def completo58B (r : Requerente53) (d : Doc53 → Bool) (e : Option RegistoEstrangeiro) (elementosDoArtigo54 : Bool) :
    Bool := completo53 r d e && elementosDoArtigo54

/-- Source: DR 84/2007 [corpo] art. 58-B n.º 2 (vigor 2024-01-18). On day `hoje` the declaration confirming the
residence permit for study or research is due: 30 days have passed since the request was filed without a written
opposition of AIMA. -/
def declaracaoInvestigadorDevida (pedido : Nat) (oposicao : Option Nat) (hoje : Nat) : Prop :=
  pedido + 30 < hoje ∧ ¬ oposicaoEmTempo pedido oposicao

/-- Lei 23/2007 article 91-C n.º 6: the decision on the researcher's request is communicated within 90 days of filing. -/
def decisaoTempestivaLei91C (pedido decisao : Nat) : Prop := pedido ≤ decisao ∧ decisao ≤ pedido + 90

/-- Finding that depends on the reading. A refusal communicated on day `o` is timely under the Act,
yet comes when the confirming declaration was already due under 58-B n.º 2, exactly for days 31 to
90 after filing. No defect if the declaration is provisional and does not prevent the refusal. -/
theorem researcher_silence_window (p o : Nat) :
    (decisaoTempestivaLei91C p o ∧ declaracaoInvestigadorDevida p (some o) o) ↔ p + 31 ≤ o ∧ o ≤ p + 90 := by
  simp [decisaoTempestivaLei91C, declaracaoInvestigadorDevida, oposicaoEmTempo]; omega

/-! ## Article 59 — victims of trafficking or of assisted illegal immigration -/

/-- Source: DR 84/2007 [corpo] art. 59 n.º 1 (vigor 2024-01-18). Who must inform the foreigner of the possibility of a
permit. -/
inductive DeveInformar
  | autoridadeJudiciaria | orgaoPoliciaCriminalCompetente | autoridadePolicial | associacaoDeProtecaoDasVitimas
  | outraAutoridadePublica
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 59 n.º 1 (vigor 2024-01-18). The duty is met by information in writing to the person,
made known to AIMA. -/
def deverDeInformarCumprido (porEscrito comConhecimentoDaAIMA : Bool) : Bool := porEscrito && comConhecimentoDaAIMA

/-- What happened to the (possible) victim. -/
inductive Gatilho
  | autoridadesSolicitamColaboracao
  | interessadoManifestaVontade
  | sinalizadoComoVitima
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 59 n.º 2 (vigor 2024-01-18). Start of the reflection period: the day on which the
investigating authorities communicate to AIMA the request for cooperation or the will to cooperate, if there are signs
that the person is a victim. Being flagged as a victim is not a trigger here. -/
def inicioReflexao (g : Gatilho) (comunicacaoAIMA : Nat) (indiciosDeVitima : Bool) : Option Nat :=
  match g with
  | .sinalizadoComoVitima => none
  | _ => if indiciosDeVitima then some comunicacaoAIMA else none

/-- Lei 23/2007 article 111 n.º 2: the period is counted from the event itself, for all three triggers. -/
def inicioReflexaoLei (_ : Gatilho) (evento : Nat) : Option Nat := some evento

inductive Passo59
  /-- AIMA starts the residence-permit procedure -/
  | iniciarProcesso
  /-- the reflection period is extended, at most to the given day -/
  | prorrogarReflexaoAte (dia : Nat)
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 59 n.ºs 3 and 4 (vigor 2024-01-18). n.º 4: if the authority finds an unequivocal will to
cooperate and strong signs that neither the cooperation nor the victim's complaint is fraudulent or unfounded, it says so
in its communication and the procedure starts at once. n.º 3: otherwise it gives an opinion during the minimum reflection
period; the procedure starts if the three requirements of Lei 23/2007 article 109 n.º 2 (interest for the
investigation, clear will to cooperate, ties with the suspects cut) are met, and if not the period is extended up to the
limit of 60 days. -/
def passo59 (inicio : Nat) (vontadeInequivoca cooperacaoGenuina queixaGenuina : Bool) (reqA reqB reqC : Bool) : Passo59 :=
  if vontadeInequivoca && cooperacaoGenuina && queixaGenuina then .iniciarProcesso
  else if reqA && reqB && reqC then .iniciarProcesso
  else .prorrogarReflexaoAte (inicio + 60)

/-- Source: DR 84/2007 [corpo] art. 59 n.º 3 (vigor 2024-01-18). The opinion is due within the legal minimum reflection
period, which Lei 23/2007 sets at 30 days. -/
def parecerEmTempo (inicio parecer : Nat) : Prop := inicio ≤ parecer ∧ parecer ≤ inicio + 30

/-- Not a finding, since the Act prevails over the regulation. With signs of victimhood, regulation
and Act give the same start exactly when the person cooperates (is not merely flagged) and AIMA is
told on the day of the event. With a delay of `k` days the 60-day maximum counted by the regulation
ends `k` days after the one of the Act. -/
theorem reflection_period_start (g : Gatilho) (evento k : Nat) :
    (inicioReflexao g (evento + k) true = inicioReflexaoLei g evento ↔ g ≠ .sinalizadoComoVitima ∧ k = 0) ∧
    passo59 (evento + k) false false false false false false = .prorrogarReflexaoAte (evento + 60 + k) := by
  constructor
  · cases g <;> simp [inicioReflexao, inicioReflexaoLei]
  · simp [passo59]; omega

/-! ## Article 61 — residence permit without a residence visa -/

/-- Alíneas of Lei 23/2007 article 122 n.º 1. -/
inductive Al122 | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s
  deriving DecidableEq, Repr

inductive Caso61
  | al (x : Al122)
  /-- parent of a child under b) (article 122 n.º 4) -/
  | progenitorDeMenor
  /-- companion or informal carer of a patient under g) (article 122 n.º 8) -/
  | acompanhanteDeDoente
  /-- long-term resident status or EU blue card cancelled without a removal decision (61 n.º 24) -/
  | estatutoCancelado
  deriving DecidableEq, Repr

/-- The general list of 61 n.º 1. -/
inductive Doc61Geral | documentoViagem | alojamento | meiosSubsistencia | registoCriminalPT | registoCriminalOrigem
  deriving DecidableEq, Repr

/-- Source: DR 84/2007 [corpo] art. 61 n.ºs 1, 2, 8 and 24 (vigor 2024-01-18). Which elements of the general list are
required: none under a) (n.º 2); no record of the country of origin under b), c), d), j) (n.º 1 e)); neither travel
document nor that record under f) (n.º 8); all in the other cases, n.º 24 included. -/
def exige61 : Caso61 → Doc61Geral → Bool
  | .al .a, _ => false
  | .al .f, .documentoViagem => false
  | .al .f, .registoCriminalOrigem | .al .b, .registoCriminalOrigem | .al .c, .registoCriminalOrigem
  | .al .d, .registoCriminalOrigem | .al .j, .registoCriminalOrigem => false
  | _, _ => true

/-- Proofs specific to one alínea. -/
inductive Doc61Esp
  | lacoFamiliar | registoNascimentoDoMenor | frequenciaEscolar | atividadeDuranteAPermanencia | localDeNascimento
  | decisaoDeTutela | decisaoDePromocaoEProtecao | doencaProlongada | servicoMilitar | perdaDeNacionalidade
  | presencaEmPT | responsabilidadesParentaisESustento | responsabilidadesParentais | autoDeDenuncia
  | colaboracaoEProvaIndiciaria | violacaoDeDireitosLaborais | cessacaoDaColaboracaoOuTransito
  | vinculoLaboralOuServicos | promessaDeVinculo | condicoesDoArtigo18CAAS | declaracaoProcuraDeTrabalho
  | elementosDoArtigo65A | qualidadeDeAcompanhante
  deriving DecidableEq, Repr

/-- Studies or research finished by the applicant. -/
inductive Conclusao | secundario | primeiroCiclo | segundoCiclo | terceiroCiclo | projetoDeInvestigacao
  deriving DecidableEq, Repr

/-- Facts on which the specific list depends. -/
structure Factos61 where
  /-- what the file proves as finished, for o) and p) -/
  conclusao : Option Conclusao
  /-- years of accreditation in Portugal proved, for l) -/
  anosAcreditado : Nat
  /-- l): applicant is the spouse, ascendant or descendant, not the agent -/
  familiarDoAgente : Bool
  /-- k): duly justified case in which proof of parental responsibilities and support is waived -/
  dispensaFundamentada : Bool
  /-- companion: filed together with the patient's request under g) -/
  simultaneoComODoente : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 61 n.º 17 (vigor 2024-01-18). Studies accepted for alínea o). -/
def concluiuParaO : Option Conclusao → Bool
  | some .secundario | some .primeiroCiclo => true
  | _ => false

/-- Source: DR 84/2007 [corpo] art. 61 n.º 18 (vigor 2024-01-18). Studies or research accepted for alínea p): "ao nível
dos 2.º e 3.º ciclos do ensino superior ou de conclusão do projeto de investigação". -/
def concluiuParaP : Option Conclusao → Bool
  | some .segundoCiclo | some .terceiroCiclo | some .projetoDeInvestigacao => true
  | _ => false

/-- Source: DR 84/2007 [corpo] art. 61 n.ºs 2, 4 to 7, 9 to 22 (vigor 2024-01-18). Whether the proofs specific to each case
are in the file. Alíneas f) and s) and the cancelled-status case have none. -/
def especifico61 (x : Factos61) (d : Doc61Esp → Bool) : Caso61 → Bool
  | .al .a => d .lacoFamiliar
  | .al .b => d .registoNascimentoDoMenor && d .frequenciaEscolar
  | .al .c => d .atividadeDuranteAPermanencia
  | .al .d => d .localDeNascimento && d .atividadeDuranteAPermanencia
  | .al .e => d .decisaoDeTutela || d .decisaoDePromocaoEProtecao
  | .al .f | .al .s | .estatutoCancelado => true
  | .al .g => d .doencaProlongada
  | .al .h => d .servicoMilitar
  | .al .i => d .perdaDeNacionalidade && d .presencaEmPT
  | .al .j => d .presencaEmPT
  | .al .k => d .registoNascimentoDoMenor && (d .responsabilidadesParentaisESustento || x.dispensaFundamentada)
  | .al .l => decide (3 ≤ x.anosAcreditado) && (!x.familiarDoAgente || d .lacoFamiliar)
  | .al .m => d .autoDeDenuncia && d .colaboracaoEProvaIndiciaria && d .violacaoDeDireitosLaborais
  | .al .n => d .cessacaoDaColaboracaoOuTransito
  | .al .o => concluiuParaO x.conclusao && d .vinculoLaboralOuServicos
  | .al .p => concluiuParaP x.conclusao && d .declaracaoProcuraDeTrabalho
  | .al .q => d .vinculoLaboralOuServicos || d .promessaDeVinculo || d .condicoesDoArtigo18CAAS
  | .al .r => d .elementosDoArtigo65A
  | .progenitorDeMenor => d .registoNascimentoDoMenor && d .responsabilidadesParentais
  | .acompanhanteDeDoente => d .qualidadeDeAcompanhante && (x.simultaneoComODoente || d .doencaProlongada)

def todos61 : List Doc61Geral :=
  [.documentoViagem, .alojamento, .meiosSubsistencia, .registoCriminalPT, .registoCriminalOrigem]

/-- Source: DR 84/2007 [corpo] art. 61 n.ºs 1 to 22 and 24 (vigor 2024-01-18). The file is complete: general list and
specific proofs. -/
def completo61 (c : Caso61) (x : Factos61) (g : Doc61Geral → Bool) (d : Doc61Esp → Bool) : Bool :=
  (todos61.all fun y => !exige61 c y || g y) && especifico61 x d c

/-- Lei 23/2007 article 122 n.º 1 p): the applicant held a permit to study in higher education (any cycle) or to do
research and has finished. -/
def lei122p : Conclusao → Bool
  | .secundario => false
  | _ => true

/-- Finding that depends on the reading. If article 122 n.º 1 p) covers every cycle, exactly the
first-cycle graduates among those it covers can never complete the file of 61 n.º 18; and without a
work or service link they cannot complete that of alínea o) either. No defect if o) is the rule for
the first cycle and p) covers the others. -/
theorem first_cycle_graduate_gap (c : Conclusao) (x : Factos61) (hx : x.conclusao = some c) :
    ((lei122p c = true ∧ ∀ g d, completo61 (.al .p) x g d = false) ↔ c = .primeiroCiclo) ∧
    (∀ g d, d .vinculoLaboralOuServicos = false → completo61 (.al .o) x g d = false) := by
  refine ⟨⟨fun ⟨h1, h2⟩ => ?_, fun h => ?_⟩, fun g d h => by simp [completo61, especifico61, h]⟩
  · have := h2 (fun _ => true) (fun _ => true)
    cases c <;> simp_all [lei122p, completo61, especifico61, concluiuParaP, todos61]
  · subst h; exact ⟨rfl, fun g d => by simp [completo61, especifico61, hx, concluiuParaP]⟩

/-- Article 53 n.º 4 asks for a foreign criminal record from everyone aged 16 or more who applies without a visa; article
61 does not ask for it under a), b), c), d), f) and j), and asks in all other cases. -/
theorem foreign_record_tension (r : Requerente53) (h : r.dispensaDeVisto = true) (h16 : 16 ≤ r.idade) (c : Caso61) :
    (exige53 r .registoCriminalEstrangeiro = true ∧ exige61 c .registoCriminalOrigem = false) ↔
      c ∈ [.al .a, .al .b, .al .c, .al .d, .al .f, .al .j] := by
  have h1 : exige53 r .registoCriminalEstrangeiro = true := by simp [exige53, h, h16]
  simp only [h1, true_and]
  cases c with
  | al x => cases x <;> decide
  | _ => decide

/-- Source: DR 84/2007 [corpo] art. 61 n.º 23 (vigor 2024-01-18). The requests of the child's parent and of the patient's
companion are decided in line with the decision on the person accompanied. -/
def decisao61n23 : Caso61 → (doAcompanhado : Decisao) → Option Decisao
  | .progenitorDeMenor, d | .acompanhanteDeDoente, d => some d
  | _, _ => none

/-- Source: DR 84/2007 [corpo] art. 61 n.ºs 24 and 25 (vigor 2024-01-18). An extension of stay may be granted while the
request of a person whose long-term status or blue card was cancelled, without a removal decision, is undecided and the
authorised stay has ended. -/
def podeProrrogarNaPendencia (c : Caso61) (decisaoDeAfastamento decidido estadaAutorizadaTerminou : Bool) : Bool :=
  c == .estatutoCancelado && !decisaoDeAfastamento && !decidido && estadaAutorizadaTerminou

/-- A conviction. -/
structure Pena where
  /-- whole months of the prison sentence imposed -/
  meses : Nat
  /-- days of the sentence beyond the whole months -/
  dias : Nat
  suspensa : Bool
  /-- intentional crime of the immigration law or connected with it, terrorism, violent, especially violent or highly
  organised crime -/
  crimeListado : Bool
  /-- maximum prison penalty of the crime in Portugal, in months -/
  molduraMaxima : Nat
  deriving Repr

/-- Days that count for n.º 27, a month taken as 30: a suspended sentence counts only for the listed
crimes. -/
def diasQueContam (p : Pena) : Nat :=
  if p.suspensa && !p.crimeListado then 0 else 30 * p.meses + p.dias

def totalQueConta : List Pena → Nat
  | [] => 0
  | p :: ps => diasQueContam p + totalQueConta ps

/-- Source: DR 84/2007 [corpo] art. 61 n.º 27 (vigor 2024-01-18). A permit without a visa is granted only to those not
sentenced to a penalty or penalties that, alone or together, exceed one year of prison. -/
def passaN27 (ps : List Pena) : Prop := totalQueConta ps ≤ 30 * 12

/-- A year and one day is more than a year, in one sentence or in two. -/
example : ¬ passaN27 [⟨12, 1, false, false, 36⟩] ∧
    ¬ passaN27 [⟨6, 0, false, false, 36⟩, ⟨6, 1, false, false, 36⟩] ∧
    passaN27 [⟨12, 0, false, false, 36⟩] := by
  simp [passaN27, totalQueConta, diasQueContam]

/-- Lei 23/2007 article 77 n.º 1 g): no conviction for a crime punishable in Portugal with more than one year of prison. -/
def passaArt77g (ps : List Pena) : Prop := ∀ p ∈ ps, p.molduraMaxima ≤ 12

/-- Neither test implies the other: 6 months for a crime punishable with up to 3 years passes only n.º 27; two sentences of
8 months for crimes punishable with up to 1 year pass only article 77. For a single conviction (within its frame) n.º 27
adds nothing to article 77. -/
theorem n27_vs_art77 :
    (∃ ps, passaN27 ps ∧ ¬ passaArt77g ps) ∧ (∃ ps, passaArt77g ps ∧ ¬ passaN27 ps) ∧
    (∀ p : Pena, 30 * p.meses + p.dias ≤ 30 * p.molduraMaxima →
      passaArt77g [p] → passaN27 [p]) := by
  refine ⟨⟨[⟨6, 0, false, false, 36⟩], ?_, ?_⟩,
    ⟨[⟨8, 0, false, false, 12⟩, ⟨8, 0, false, false, 12⟩], ?_, ?_⟩, ?_⟩
  · simp [passaN27, totalQueConta, diasQueContam]
  · simp [passaArt77g]
  · simp [passaArt77g]
  · simp [passaN27, totalQueConta, diasQueContam]
  · intro p h1 h2
    have h3 : p.molduraMaxima ≤ 12 := h2 p (by simp)
    simp only [passaN27, totalQueConta, diasQueContam]
    split <;> omega

/-! ## Article 62 — exceptional regime (Lei 23/2007 article 123) -/

structure Ficheiro62 where
  documentoViagem : Bool
  /-- proved impossibility of obtaining a travel document -/
  impossibilidadeDeDocumento : Bool
  comprovativoDeIdentidade : Bool
  registo : Option RegistoEstrangeiro
  /-- signs that the applicant was in Portugal for more than one year in the last five -/
  indiciosMaisDeUmAnoEmCinco : Bool
  registoCriminalPT : Bool
  situacaoExcecional : Bool
  atividadeRelevante : Bool
  deriving Repr

/-- Source: DR 84/2007 [corpo] art. 62 n.º 1 (vigor 2024-01-18). File of the procedure opened by the administration: travel
document, or proof of identity when a travel document is proved impossible to obtain; criminal record of the country of
nationality or of more than one year's residence; Portuguese criminal record if there are signs of more than one year in
Portugal in the last five; and proof of the exceptional situation (humanitarian or national interest) or of the relevant
scientific, cultural, sporting, economic or social activity. -/
def completo62 (f : Ficheiro62) : Bool :=
  (f.documentoViagem || (f.impossibilidadeDeDocumento && f.comprovativoDeIdentidade)) && registoAceite f.registo &&
  (!f.indiciosMaisDeUmAnoEmCinco || f.registoCriminalPT) && (f.situacaoExcecional || f.atividadeRelevante)

/-- Source: DR 84/2007 [corpo] art. 62 n.º 2 (vigor 2024-01-18). AIMA must treat more than one year
in the labour market as a humanitarian reason, after weighing the circumstances of the case
(`ponderacaoFavoravel`). `diasNoMercadoLaboral`: days beyond the whole months. -/
def insercaoLaboralComoRazaoHumanitaria (mesesNoMercadoLaboral diasNoMercadoLaboral : Nat)
    (ponderacaoFavoravel : Bool) : Bool :=
  (decide (12 < mesesNoMercadoLaboral) ||
    (mesesNoMercadoLaboral == 12 && decide (0 < diasNoMercadoLaboral))) && ponderacaoFavoravel

/-- A year to the day is not more than a year; a year and twenty days is. -/
example : insercaoLaboralComoRazaoHumanitaria 12 0 true = false ∧
    insercaoLaboralComoRazaoHumanitaria 12 20 true = true := by
  decide +kernel

end Law.Acts.DR_84_2007.P002
