import Law.Common
import Law.Prazos.Counting

/-!
# DL 142/2006 (SNIRA, identification, registration and movement of animals): definitions, records, deadlines,
# traceability measures, coimas

## Articles formalized
Decree: arts. 2 (definitions c), d), i), o)), 4.º-B (changes and cancellation of registrations), 5 (holders'
information and retention duties), 7 (SNIRA communications and their deadlines), 12 (transporters), 16 (destruction and
archiving of identification means and documents), 23 (traceability measures), 24 (coima frames), 25 (accessory
sanctions), 28 (allocation of coima proceeds), 32 (entry into force), and the text stored as `[decreto] art. 3`
(register of stocks and movements for "outras espécies").
Annex I (bovines): arts. 2, 3, 6. Annex II (sheep and goats): arts. 2, 5, 7. Annex III (pigs): art. 1.
Annex V (poultry): art. 5. Annex VI (leporids): art. 3.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`), the day of the event excluded; a period of `n` days ends on day `s + n`.
  Art. 5 n.º 4 makes SNIRA communication periods "contínuos", and 4.º-B n.ºs 1 and 2 say "dias contínuos", so every
  calendar day counts and no transfer of the end day is applied. Periods in months or years use `Law.Prazos.addMonths`.
* Art. 7 n.º 8: 7 days on the iDigital platform, 4 days otherwise, counted from the occurrence; for bovine births from
  the day the ear tag is applied, unless the derogation of annex I art. 2 n.º 3 was applied (then from the birth).
* Art. 24: amounts in cents. "por animal ou lote de animais movimentados quando estes não ultrapassem o número de
  cinco" (n.ºs 1 and 3) is read as: minimum = unit amount × number of animals (or lots) up to five, fixed amount
  above five; the fixed amount equals five units, so the minimum is continuous (`n1_min_continuous`). N.º 8 halves both
  limits for attempt and negligence.
* Art. 23 n.ºs 3 and 4: `limitN3 n k` (n animals, k failing identification or registration requirements) is
  `5k > n` (more than 20 %), and for holdings with ten animals or fewer additionally `k > 2`.
* Art. 2 d) "não abrangido pela alínea anterior": an animal for slaughter is never one for breeding or production.
* Annex I art. 3 n.º 1 "no prazo de 90 dias a contar da entrada em vigor do presente decreto-lei": the text was
  amended (vigor 2015-08-30), so which decree is meant is a parameter (`entradaVigor`).
* Annex III art. 1 n.ºs 8 and 9: character sizes in millimetres as (first, second) dimension, "4 mm x 3 mm" and
  "8 mm x 4 mm"; 48 hours are kept as hours.
* Judgments ("gravidade", "dúvidas" after technical analysis, traceability "não possa ser assegurada", competent
  authority's authorisation) are `Bool` inputs.

## Notes (not findings)
* Art. 23 n.º 1 imposes the movement limitation as soon as one animal fails the identification/registration
  requirements, while n.ºs 3 and 4 impose a limitation on all animals of a holding or grouping centre only above 20 %,
  and for holdings with ten animals or fewer "apenas" when more than two animals are not identified. Read side by side,
  n.º 1 would make n.ºs 3 and 4 idle (`n1_vs_n3_differ`). Reading n.ºs 3 and 4 as the special rule for holdings and
  grouping centres, leaving n.º 1 for other establishments (slaughterhouses, entrepostos), gives every paragraph a
  function (`limitacaoEspecial`); it is recorded as a reading, not a finding. With n.º 4 the threshold is exactly three
  failing animals for every holding of up to 14 animals (`limitN3_small`), so there is no cliff at ten.
* Art. 24 n.º 5 a) cites "alínea a) do n.º 1 do artigo 4.º-B", but art. 4.º-B n.º 1 has no alíneas; the offence is
  read as the failure to communicate the changes of 4.º-B n.º 1 within its 30 days (drafting slip, no rule removed).
* Art. 24 n.º 8 is followed in the DB by alíneas a) and b) ("Encerramento de estabelecimento…", "Suspensão de
  autorizações…"), which repeat art. 25 n.º 1 f) and g): a DB artefact, ignored.
* The text stored as `[decreto] art. 3` (vigor 2009-02-08) is the register of stocks and movements of "outras espécies
  pecuárias" (it matches the structure of annex V art. 5 and annex VI art. 3), not the decree's own art. 3 on
  registration cited by art. 24 n.º 7 a). It is formalized as stored and cited under the DB key.
* Annex I art. 2 n.º 3: the derogation sets a latest date "o mais tardar, quando o vitelo tiver seis meses, for separado
  da mãe ou deixar a exploração"; when the calf is separated earlier than day 20 it ends before the ordinary 20 days
  (`derrogacao_pode_antecipar`). Harmless, since the derogation is optional.
* Art. 7 n.º 8 with annex I art. 2 n.º 2: a bovine birth may be reported up to 27 days after the birth on iDigital
  (`nascimento_bovino_27`); under the derogation the period runs from the birth and may end before the calf must be
  tagged.
* Art. 12 n.º 3 (keep the proof of the last cleaning until the next one) is covered during transport by n.º 5 (the last
  six). Art. 7 n.º 10 "no prazo a que se refere o número anterior" points at n.º 9, which itself points at n.º 8.

## Findings
* `n2_frame_empty`, `n4_frame_empty`, `n2_coherent_iff`, `n2_negligence_empty`: depends on the
  reading. Art. 24 n.º 2 (wording in force since 2017-03-24) has a «coima cujo montante mínimo é de
  (euro) 50 por animal, até ao montante máximo de (euro) 1870, no caso de pessoas singulares, e de
  (euro) 22 440, no caso de pessoas coletivas»; n.º 4 has the same with 25 € per animal. N.ºs 1 and
  3 treat the batch («lote») apart and fix the minimum above five animals; n.ºs 2 and 4 do not.
  - one late communication covering several animals is one offence, the minimum is multiplied by the
    animals and both limits bind: the minimum exceeds the maximum for a natural person from 38
    animals (n.º 2) or 75 (n.º 4), and for a legal person from 449 or 898; halving under n.º 8 does
    not help;
  - each animal is a separate offence, or «até ao montante máximo» also caps the minimum: the frame
    is never empty. No defect.

## Left out
Definitions that only name things (art. 2 b), e), g), h), m), q)–hh)); the content of the records (lists of fields in
art. 12 n.º 4 and the RED articles); the despachos that set procedures (art. 7 n.º 7, art. 12 n.º 2, annex I art. 2
n.ºs 4 and 6, annex II art. 2 n.º 5); access to information by the Commission (art. 5 n.º 2); the choice of
identification means beyond those whose number or deadline is fixed.
-/

namespace Law.Acts.DL_142_2006.P007

open Law (Date Cents Rate)
open Law.Prazos (addMonths)

/-- A day `d` is within `n` continuous days after the event on day `s` (event day excluded). -/
def within (s n d : Nat) : Bool := decide (d ≤ s + n)

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-! ## Art. 2 — definitions -/

/-- Destination of an animal (art. 2 c), d)). -/
inductive Destino
  | matadouro
  /-- grouping centre from which the animal can only go to a slaughterhouse -/
  | centroAgrupamentoAbate
  | reproducao | leite | carne | tiro | exposicoes
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 2 c) (vigor 2017-03-24). «Animal para abate»: destined to a slaughterhouse, or to
a grouping centre from which it can only go to a slaughterhouse. -/
def paraAbate : Destino → Bool
  | .matadouro | .centroAgrupamentoAbate => true
  | _ => false

/-- Source: DL 142/2006 [decreto] art. 2 d) (vigor 2017-03-24). «Animal para reprodução ou produção»: not covered by c),
and destined to breeding, milk or meat production, draught work, or shows and cultural or sporting events. -/
def paraReproducaoProducao (x : Destino) : Bool :=
  !paraAbate x && match x with
    | .reproducao | .leite | .carne | .tiro | .exposicoes => true
    | _ => false

theorem abate_excludes_reproducao (x : Destino) : ¬ (paraAbate x = true ∧ paraReproducaoProducao x = true) := by
  cases x <;> decide

/-- Facts about a person dealing in animals (day numbers). -/
structure Negociante where
  compraEVende : Bool
  finsComerciais : Bool
  rotacaoRegular : Bool
  diaAquisicao : Nat
  /-- day of resale, or of transfer to premises not owned by the person; `none` if neither -/
  diaRevendaOuTransferencia : Option Nat
  deriving Repr

/-- Source: DL 142/2006 [decreto] art. 2 i) (vigor 2017-03-24). «Comerciante»: buys and sells for commercial purposes,
with regular rotation, and resells or moves the animals to premises not his own within at most 30 days of acquisition. -/
def comerciante (p : Negociante) : Bool :=
  p.compraEVende && p.finsComerciais && p.rotacaoRegular &&
    match p.diaRevendaOuTransferencia with
    | some d => decide (p.diaAquisicao ≤ d) && within p.diaAquisicao 30 d
    | none => false

/-- Source: DL 142/2006 [decreto] art. 2 o) (vigor 2017-03-24). «Detentor de animais»: any person responsible for the
animals, transporters excepted (they are defined separately in hh)). -/
def detentor (responsavel transportador : Bool) : Bool := responsavel && !transportador

/-! ## Art. 4.º-B — changes and cancellation of registrations -/

inductive Alteracao
  | tipoEstabelecimento | operadoresAssociados | areas
  | numeroAnimais
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 7 n.º 8 (vigor 1900-01-01). SNIRA communication period: 7 days on the iDigital
platform, 4 days otherwise. -/
def prazoComunicacao (idigital : Bool) : Nat := if idigital then 7 else 4

/-- Source: DL 142/2006 [decreto] art. 4-B n.º 1 (vigor 2017-03-24). Period (continuous days) for the operator to
communicate a change: 30 days for type, associated operators or areas; the art. 7 n.º 8 period for the number of
animals or seminal products. -/
def prazoAlteracao (a : Alteracao) (idigital : Bool) : Nat :=
  match a with
  | .numeroAnimais => prazoComunicacao idigital
  | _ => 30

/-- Source: DL 142/2006 [decreto] art. 4-B n.º 2 (vigor 2017-03-24). A registration (operator, establishment or
production-unit mark) is cancelled automatically when activity has not started within 90 continuous days. -/
def canceladoAutomaticamente (diaRegisto : Nat) (inicio : Option Nat) (hoje : Nat) : Bool :=
  decide (diaRegisto + 90 < hoje) &&
    match inicio with
    | some i => !within diaRegisto 90 i
    | none => true

/-- Source: DL 142/2006 [decreto] art. 4-B n.º 3 (vigor 2017-03-24). The authority may cancel when, for more than 12
months, there have been neither communications to SNIRA nor animals (last day of either given). -/
def podeCancelar (ultimaComunicacaoOuAnimais hoje : Date) : Bool :=
  decide (addMonths ultimaComunicacaoOuAnimais 12 < hoje)

/-! ## Art. 5 — holders' duties -/

/-- Source: DL 142/2006 [decreto] art. 5 n.º 3 (vigor 2017-03-24). Records, copies of movement declarations or
circulation guides and declarations to SNIRA must be kept for at least three years: discarding on `fim` is lawful only
from three years after `doc`. -/
def conservacaoArt5 (doc fim : Date) : Bool := decide (addMonths doc 36 ≤ fim)

/-- Source: DL 142/2006 [decreto] art. 5 n.º 1 (vigor 2017-03-24). Holders must provide, on request of the authority,
the information on origin, identification and destination of animals or germinal products they had. Breach when a
request was made and not answered. -/
def violaArt5n1 (pedido fornecido : Bool) : Bool := pedido && !fornecido

/-! ## Art. 7 — SNIRA communications -/

inductive Especie
  | bovina | ovina | caprina | suina | aves | leporideos | outra
  deriving DecidableEq, Repr

inductive Ocorrencia
  | movimentacao
  /-- death or disappearance not communicated to SIRCA -/
  | morteDesaparecimento
  /-- bovine death not collected by SIRCA -/
  | morteNaoRecolhida
  | nascimento
  | quedaMarca
  /-- electronic (re)identification code of sheep/goats -/
  | codigoEletronico
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 7 n.ºs 3, 4, 5 e 6 (vigor 1900-01-01). Which holders must communicate which
occurrence to the database: movements, every species (n.º 3); deaths and disappearances not communicated to SIRCA,
bovines, sheep and goats (n.º 4), and bovine deaths not collected by SIRCA (n.º 4); births and ear-tag falls, bovines
(n.º 5); electronic codes, sheep and goats (n.º 6). -/
def deveComunicar : Especie → Ocorrencia → Bool
  | _, .movimentacao => true
  | .bovina, .morteDesaparecimento | .ovina, .morteDesaparecimento | .caprina, .morteDesaparecimento => true
  | .bovina, .morteNaoRecolhida => true
  | .bovina, .nascimento | .bovina, .quedaMarca => true
  | .ovina, .codigoEletronico | .caprina, .codigoEletronico => true
  | _, _ => false

/-- Source: DL 142/2006 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Last day to communicate: 7 days (iDigital) or 4
days from the occurrence; for a bovine birth, from the day the ear tag was applied unless the annex I art. 2 n.º 3
derogation was applied. -/
def fimComunicacao (e : Especie) (o : Ocorrencia) (idigital derrogacao : Bool) (diaOcorrencia diaMarca : Nat) : Nat :=
  let inicio := if e = .bovina ∧ o = .nascimento ∧ derrogacao = false then diaMarca else diaOcorrencia
  inicio + prazoComunicacao idigital

/-- Source: DL 142/2006 [decreto] art. 7 n.º 10 (vigor 1900-01-01). Slaughterhouses (and, by n.º 11, carcass collection
centres) must enter slaughter data daily: data of the slaughter on day `s` entered on day `d` complies iff `d = s`. -/
def abateIntroduzidoDiariamente (s d : Nat) : Bool := decide (d = s)

/-! ## Art. 12 — transporters -/

/-- Source: DL 142/2006 [decreto] art. 12 n.º 7 a) e b) (vigor 2015-08-30). The transporter may load only animals that
are identified or marked and accompanied by the required documents, and must refuse the others. -/
def podeTransportar (identificado documentado : Bool) : Bool := identificado && documentado

/-- Source: DL 142/2006 [decreto] art. 12 n.º 6 (vigor 2015-08-30). No contact with animals of lower health status at
any point of the journey, unless the last transport goes directly to the slaughterhouse. -/
def contactoPermitido (estatutoInferior ultimoDiretoMatadouro : Bool) : Bool :=
  !estatutoInferior || ultimoDiretoMatadouro

/-- Source: DL 142/2006 [decreto] art. 12 n.º 4 (vigor 2015-08-30). The per-vehicle record is kept for at least three
years. -/
def conservacaoRegistoVeiculo (registo fim : Date) : Bool := decide (addMonths registo 36 ≤ fim)

/-- Source: DL 142/2006 [decreto] art. 12 n.º 5 (vigor 2015-08-30). During transport, proofs of the last six cleanings
and disinfections (or of all, if fewer were done) must be kept. -/
def comprovativosOk (realizadas guardadas : Nat) : Bool := decide (min 6 realizadas ≤ guardadas)

/-- Source: DL 142/2006 [decreto] art. 12 n.º 8 (vigor 2015-08-30). Art. 12 binds transporters and, with adaptations,
holders who transport their own animals. -/
def art12Aplica (transportador detentorTransportaProprios : Bool) : Bool := transportador || detentorTransportaProprios

/-! ## Art. 16 — destruction and archiving -/

inductive Documento | meioIdentificacao | passaporte | documentacaoSuporte
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 16 n.ºs 2 e 3 (vigor 2017-03-24). Archiving period in months before destruction:
identification means and passports one month; supporting documentation of registration and movement three years. -/
def mesesArquivo : Documento → Nat
  | .meioIdentificacao | .passaporte => 1
  | .documentacaoSuporte => 36

/-- Source: DL 142/2006 [decreto] art. 16 n.º 1 (vigor 2017-03-24). Destruction on `fim` of a document archived on
`arquivo` is lawful only after the archiving period. -/
def inutilizacaoLicita (d : Documento) (arquivo fim : Date) : Bool := decide (addMonths arquivo (mesesArquivo d) ≤ fim)

/-! ## Art. 23 — traceability -/

/-- Source: DL 142/2006 [decreto] art. 23 n.º 1 a)-c) (vigor 2017-03-24). Movement limitation of all animals to and
from the establishment when at least one animal is not correctly identified, or the SNIRA records are wrong (animals in
the register but absent count as correct when their regular movement elsewhere is documented). `k` = failing animals. -/
def limitN1 (k : Nat) : Bool := decide (0 < k)

/-- Facts of one animal checked under art. 23 n.º 1. -/
structure Verificacao where
  identificado : Bool
  observado : Bool
  registoCorreto : Bool
  /-- documents of regular movement to another establishment (for animals in the register but not observed) -/
  documentosMovimento : Bool
  deriving Repr

/-- Source: DL 142/2006 [decreto] art. 23 n.º 1 a)-c) (vigor 2017-03-24). Whether one animal meets the requirements. -/
def cumpreRequisitos (v : Verificacao) : Bool :=
  if v.observado then v.identificado && v.registoCorreto else v.documentosMovimento

/-- Source: DL 142/2006 [decreto] art. 23 n.ºs 3 e 4 (vigor 2017-03-24). Immediate limitation of all animals of a
holding or grouping centre with `n` animals, `k` of which fail identification/registration: more than 20 %, and for
`n ≤ 10` only when more than two. -/
def limitN3 (n k : Nat) : Bool := decide (n < 5 * k) && (decide (10 < n) || decide (2 < k))

/-- With n.º 4 the n.º 3 threshold is exactly three failing animals for any holding of up to 14 animals. -/
theorem limitN3_small (n k : Nat) (hn : n ≤ 14) : limitN3 n k = true ↔ 3 ≤ k := by
  unfold limitN3; by_cases h : 10 < n <;> simp [h] <;> omega

theorem limitN3_mono_k (n k k' : Nat) (h : k ≤ k') (hl : limitN3 n k = true) : limitN3 n k' = true := by
  unfold limitN3 at *; simp at *; omega

/-- Read side by side, n.º 1 limits a five-animal holding with one failing animal and n.ºs 3–4 do not. -/
theorem n1_vs_n3_differ : limitN1 1 = true ∧ limitN3 5 1 = false := by decide

/-- Source: DL 142/2006 [decreto] art. 23 n.ºs 1, 3 e 4 (vigor 2017-03-24). Reading by speciality: n.ºs 3 and 4 for
holdings and grouping centres, n.º 1 for other establishments. -/
def limitacaoEspecial (exploracaoOuCentro : Bool) (n k : Nat) : Bool :=
  if exploracaoOuCentro then limitN3 n k else limitN1 k

/-- Source: DL 142/2006 [decreto] art. 23 n.º 5 (vigor 2017-03-24). Limitation when the holder did not register
movements, or a bovine birth, in SNIRA within the legal period (communication day `c`, or none, vs last day `fim`). -/
def limitN5 (fim : Nat) (c : Option Nat) (hoje : Nat) : Bool :=
  match c with
  | some d => decide (fim < d)
  | none => decide (fim < hoje)

/-- Source: DL 142/2006 [decreto] art. 23 n.º 6 (vigor 2017-03-24). Limitations last until the occurrences that caused
them are resolved. -/
def limitacaoMantem (imposta resolvida : Bool) : Bool := imposta && !resolvida

/-- Source: DL 142/2006 [decreto] art. 23 n.º 2 (vigor 2017-03-24). Animals found not to match SNIRA are sequestered at
once; after seven days without proof of compliance, the authority may order seizure for slaughter and destruction if
traceability or health status cannot be ensured. -/
def podeApreender (diaSequestro hoje : Nat) (cumprimentoDemonstrado rastreabilidadeAssegurada : Bool) : Bool :=
  decide (diaSequestro + 7 < hoje) && !cumprimentoDemonstrado && !rastreabilidadeAssegurada

/-- Source: DL 142/2006 [decreto] art. 23 n.º 7 (vigor 2017-03-24). With reasoned doubts on identification or
traceability after technical analysis, the authority may order destruction without compensation; returns the
compensation owed (always zero) and whether the holder bears slaughter and destruction costs. -/
def destruicaoSemCompensacao (duvidasFundamentadas decidido : Bool) : Option (Cents × Bool) :=
  if duvidasFundamentadas && decidido then some (0, true) else none

/-! ## Art. 24 — coimas (cents) -/

structure Moldura where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

def coerente (m : Moldura) : Bool := decide (m.min ≤ m.max)

/-- Maxima of n.ºs 1-6: 1 870 € natural, 22 440 € legal persons. -/
def maxBase (singular : Bool) : Nat := if singular then 187000 else 2244000

/-- Source: DL 142/2006 [decreto] art. 24 n.º 1 (vigor 2017-03-24). Late communication of bovine movements: minimum 50 €
per animal or lot up to five, 250 € above five; maximum 1 870 € per lot (natural) or 22 440 € (legal person). -/
def molduraN1 (singular : Bool) (n : Nat) : Moldura :=
  ⟨if n ≤ 5 then 5000 * n else 25000, maxBase singular⟩

/-- Source: DL 142/2006 [decreto] art. 24 n.º 2 (vigor 2017-03-24). Late communication of bovine births, deaths,
disappearances and ear-tag falls: minimum 50 € per animal; maximum 1 870 € / 22 440 €. -/
def molduraN2 (singular : Bool) (n : Nat) : Moldura := ⟨5000 * n, maxBase singular⟩

/-- Source: DL 142/2006 [decreto] art. 24 n.º 3 (vigor 2017-03-24). Late communication of movements of sheep, goats,
pigs, poultry, leporids and other species: minimum 25 € per animal or lot up to five, 125 € above; maximum per lot
1 870 € / 22 440 €. -/
def molduraN3 (singular : Bool) (n : Nat) : Moldura :=
  ⟨if n ≤ 5 then 2500 * n else 12500, maxBase singular⟩

/-- Source: DL 142/2006 [decreto] art. 24 n.º 4 (vigor 2017-03-24). Late communication of sheep/goat electronic codes,
deaths and disappearances: minimum 25 € per animal; maximum 1 870 € / 22 440 €. -/
def molduraN4 (singular : Bool) (n : Nat) : Moldura := ⟨2500 * n, maxBase singular⟩

/-- The fixed-amount paragraphs of art. 24. -/
inductive Numero | n5 | n6 | n7
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 24 n.ºs 5, 6 e 7 (vigor 2017-03-24). N.º 5 (registration changes, 4.º-B n.º 1;
register updates in annexes III, V, VI, VII): 50 €–1 870 € / 22 440 €. N.º 6 (stock declarations): 100 €–1 870 € /
22 440 €. N.º 7 (alíneas a)–gg)): 250 €–3 740 € / 44 890 €. -/
def molduraFixa (p : Numero) (singular : Bool) : Moldura :=
  match p with
  | .n5 => ⟨5000, maxBase singular⟩
  | .n6 => ⟨10000, maxBase singular⟩
  | .n7 => ⟨25000, if singular then 374000 else 4489000⟩

/-- Source: DL 142/2006 [decreto] art. 24 n.º 8 (vigor 2017-03-24). Attempt and negligence are punishable, with minimum
and maximum halved. -/
def reduzida (m : Moldura) (tentativaOuNegligencia : Bool) : Moldura :=
  if tentativaOuNegligencia then ⟨m.min / 2, m.max / 2⟩ else m

theorem n1_min_continuous (s : Bool) : (molduraN1 s 5).min = (molduraN1 s 6).min := rfl

theorem n1_coherent (s : Bool) (n : Nat) : coerente (molduraN1 s n) = true := by
  unfold coerente molduraN1 maxBase; cases s <;> by_cases h : n ≤ 5 <;> simp [h] <;> omega

theorem n3_coherent (s : Bool) (n : Nat) : coerente (molduraN3 s n) = true := by
  unfold coerente molduraN3 maxBase; cases s <;> by_cases h : n ≤ 5 <;> simp [h] <;> omega

/-- Finding that depends on the reading: if the minimum is multiplied by the animals and both limits
bind, the n.º 2 frame is empty from 38 animals (natural person) and from 449 (legal person). No
defect if each animal is a separate offence or the maximum caps the minimum. -/
theorem n2_coherent_iff (s : Bool) (n : Nat) :
    coerente (molduraN2 s n) = true ↔ n ≤ (if s then 37 else 448) := by
  unfold coerente molduraN2 maxBase; cases s <;> simp <;> omega

/-- The first empty n.º 2 frames, on the same reading as `n2_coherent_iff`. -/
theorem n2_frame_empty : coerente (molduraN2 true 38) = false ∧ coerente (molduraN2 false 449) = false := by decide

/-- Finding that depends on the same reading: the n.º 4 frame is empty from 75 animals (natural
person) and from 898 (legal person). -/
theorem n4_frame_empty (s : Bool) (n : Nat) (h : (if s then 75 else 898) ≤ n) :
    coerente (molduraN4 s n) = false := by
  unfold coerente molduraN4 maxBase; cases s <;> simp at * <;> omega

/-- On the same reading, halving under n.º 8 keeps the n.º 2 inversion. -/
theorem n2_negligence_empty (s : Bool) (n : Nat) (h : (if s then 38 else 449) ≤ n) :
    coerente (reduzida (molduraN2 s n) true) = false := by
  unfold coerente reduzida molduraN2 maxBase; cases s <;> simp at * <;> omega

theorem fixa_coherent (p : Numero) (s t : Bool) : coerente (reduzida (molduraFixa p s) t) = true := by
  cases p <;> cases s <;> cases t <;> decide

/-! ## Art. 25 — accessory sanctions -/

inductive SancaoAcessoria
  | perdaObjetos | interdicaoProfissao | privacaoSubsidio | privacaoFeiras | privacaoConcursos
  | encerramento | suspensaoLicencas
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Maximum duration in months, from the decision
becoming final: two years for alíneas b) to g); none fixed for a) (forfeiture). -/
def duracaoMaxima : SancaoAcessoria → Option Nat
  | .perdaObjetos => none
  | _ => some 24

/-- Source: DL 142/2006 [decreto] art. 25 n.ºs 1 e 2 (vigor 1900-01-01). An accessory sanction from final decision
`transito` until `fim` is admissible if applied with a coima, warranted by gravity and fault, and within the maximum
duration. -/
def sancaoAdmissivel (s : SancaoAcessoria) (comCoima justificadaGravidadeCulpa : Bool) (transito fim : Date) : Bool :=
  comCoima && justificadaGravidadeCulpa &&
    match duracaoMaxima s with
    | some m => decide (fim ≤ addMonths transito m)
    | none => true

/-! ## Art. 28 — allocation of coima proceeds (milli-percent) -/

inductive Beneficiario | autuante | instrutor | decisor | estado
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [decreto] art. 28 a)-d) (vigor 1900-01-01). Shares of the proceeds: 10 % to the entity that
drew up the report, 10 % to the one that investigated, 20 % to the one that applied the coima, 60 % to the State. -/
def quota : Beneficiario → Rate
  | .autuante => 10000
  | .instrutor => 10000
  | .decisor => 20000
  | .estado => 60000

theorem quotas_somam_100 : quota .autuante + quota .instrutor + quota .decisor + quota .estado = 100000 := by decide

/-! ## Art. 32 — entry into force -/

/-- Source: DL 142/2006 [decreto] art. 32 (vigor 1900-01-01). Entry into force 120 days after publication (Diário da
República of 2006-07-27). -/
def entradaEmVigor : Date := Date.addDays ⟨2006, 7, 27⟩ 120

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2006, 11, 24⟩ := by decide

/-! ## Annex I — bovines -/

/-- Source: DL 142/2006 [anexo] art. 2 n.º 1 (vigor 2017-03-24). Every bovine carries at least two authorised means of
identification. -/
def identificacaoBovinoSuficiente (meiosAutorizados : Nat) : Bool := decide (2 ≤ meiosAutorizados)

/-- Source: DL 142/2006 [anexo] art. 2 n.º 2 (vigor 2017-03-24). Days from birth to apply a means of identification:
20, or 60 for a second means that is a ruminal bolus. -/
def diasIdentificacao (segundoMeio bolo : Bool) : Nat := if segundoMeio && bolo then 60 else 20

/-- Source: DL 142/2006 [anexo] art. 2 n.º 2 (vigor 2017-03-24). No bovine leaves the holding of birth before both
means are applied. -/
def podeSairExploracaoNascimento (meiosAplicados : Nat) : Bool := decide (2 ≤ meiosAplicados)

/-- Conditions of the derogation in annex I art. 2 n.º 3. -/
structure CondDerrogacao where
  autorizada : Bool
  extensivoOuArLivre : Bool
  deficienciasNaturais : Bool
  contactoReduzidoOuAgressivo : Bool
  associavelMae : Bool
  deriving Repr

/-- Source: DL 142/2006 [anexo] art. 2 n.º 3 a)-d) (vigor 2017-03-24). The derogation needs a case-by-case
authorisation and all four conditions. -/
def derrogacaoAplica (c : CondDerrogacao) : Bool :=
  c.autorizada && c.extensivoOuArLivre && c.deficienciasNaturais && c.contactoReduzidoOuAgressivo && c.associavelMae

/-- Source: DL 142/2006 [anexo] art. 2 n.ºs 2 e 3 (vigor 2017-03-24). Last day to apply the ear tags (first means):
20 days after birth; under the derogation, at the latest when the calf is six months old, is separated from its mother
or leaves the holding, whichever comes first. -/
def limiteMarcacao (c : CondDerrogacao) (nascimento separacao saida : Date) : Date :=
  if derrogacaoAplica c then dmin (addMonths nascimento 6) (dmin separacao saida)
  else Date.addDays nascimento 20

def condTodas : CondDerrogacao := ⟨true, true, true, true, true⟩

/-- A calf separated on day 10 must be tagged by day 10 under the derogation, before the ordinary 20 days. -/
theorem derrogacao_pode_antecipar :
    limiteMarcacao condTodas ⟨2024, 1, 1⟩ ⟨2024, 1, 11⟩ ⟨2024, 12, 1⟩ <
      limiteMarcacao { condTodas with autorizada := false } ⟨2024, 1, 1⟩ ⟨2024, 1, 11⟩ ⟨2024, 12, 1⟩ := by decide

/-- On iDigital and without the derogation, a bovine birth may be reported up to 27 days after birth. -/
theorem nascimento_bovino_27 (b m : Nat) (hm : m ≤ b + diasIdentificacao false false) :
    fimComunicacao .bovina .nascimento true false b m ≤ b + 27 := by
  simp [fimComunicacao, diasIdentificacao, prazoComunicacao] at *; omega

theorem nascimento_bovino_derrogacao (b m : Nat) :
    fimComunicacao .bovina .nascimento true true b m = b + 7 := by
  simp [fimComunicacao, prazoComunicacao]

inductive Raca | holsteinFrisia | bravaLide | outra
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [anexo] art. 3 n.ºs 1 e 2 (vigor 2015-08-30). Pure-bred bovines in herd books or zootechnical
registers need an approved electronic means besides ear tags, except Holstein-Friesian and brava de lide. -/
def precisaEID (racaPuraInscrita : Bool) (r : Raca) : Bool :=
  racaPuraInscrita && (r != .holsteinFrisia) && (r != .bravaLide)

/-- Source: DL 142/2006 [anexo] art. 3 n.º 1 (vigor 2015-08-30). When the electronic means is due: at the evaluation for
the adult book (day `avaliacao`), or, for animals already in the adult book, 90 days after entry into force. -/
def limiteEID (jaNoLivroAdultos : Bool) (avaliacao entradaVigor : Nat) : Nat :=
  if jaNoLivroAdultos then entradaVigor + 90 else avaliacao

/-- Source: DL 142/2006 [anexo] art. 6 n.ºs 1, 2 e 3 (vigor 2015-08-30). Third-country bovine checked at a border
inspection post and staying in the EU: two ear tags at the holding of destination within 20 days of the check and before
leaving; not required if destined to a slaughterhouse where the check is made and slaughtered within 20 days. Returns the
last day for tagging, or `none` if exempt. EU-origin bovines keep their original tag (n.º 1). -/
def limiteIdentificacaoPaisTerceiro (diaControlo : Nat) (matadouroComControlo : Bool) (diaAbate : Option Nat) :
    Option Nat :=
  match matadouroComControlo, diaAbate with
  | true, some a => if within diaControlo 20 a then none else some (diaControlo + 20)
  | _, _ => some (diaControlo + 20)

/-! ## Annex II — sheep and goats -/

/-- Source: DL 142/2006 [anexo2] art. 2 n.º 1 (vigor 2015-08-30). Sheep and goats born after 2009-12-31 carry an
approved ear tag and a second, electronic, means. -/
def precisaDuplaIdentificacao (nascimento : Date) : Bool := decide (⟨2009, 12, 31⟩ < nascimento)

/-- Source: DL 142/2006 [anexo2] art. 2 n.ºs 3 e 4 (vigor 2015-08-30). Age (months) by which the holder must identify:
six, extendable to nine for extensive or open-air holdings. -/
def idadeMaxIdentificacao (extensivo prorrogado : Bool) : Nat := if extensivo && prorrogado then 9 else 6

/-- Source: DL 142/2006 [anexo2] art. 2 n.º 3 (vigor 2015-08-30). No sheep or goat leaves the holding without being
identified or re-identified. -/
def podeSairOvino (identificado : Bool) : Bool := identificado

inductive MarcacaoOvino
  /-- one ear tag in the left ear, art. 5 n.ºs 1-2 -/
  | marcaUnicaEsquerda
  /-- ear tag + electronic means, arts. 2 and 3 -/
  | completa
  deriving DecidableEq, Repr

/-- Source: DL 142/2006 [anexo2] art. 5 n.ºs 1 e 3 (vigor 2017-03-24). Sheep and goats for slaughter before 12 months,
not for intra-EU or third-country trade, need only one left ear tag; kept beyond 12 months or destined to such trade
they need the full marking. -/
def marcacaoExigida (abateAntes12 comercioExterno : Bool) (idadeMeses : Nat) : MarcacaoOvino :=
  if abateAntes12 && !comercioExterno && idadeMeses ≤ 12 then .marcaUnicaEsquerda else .completa

/-- Source: DL 142/2006 [anexo2] art. 5 n.º 4 (vigor 2017-03-24). Such animals moved to rearing and finishing units keep
the birth mark and must be marked again with the rearing unit code before leaving it. -/
def podeSairRecria (marcaNascimento marcaRecria : Bool) : Bool := marcaNascimento && marcaRecria

theorem marcacao_12_meses (a c : Bool) (m : Nat) (h : 12 < m) : marcacaoExigida a c m = .completa := by
  unfold marcacaoExigida; have : ¬ m ≤ 12 := by omega
  simp [this]

/-- Source: DL 142/2006 [anexo2] art. 7 n.ºs 2 e 4 (vigor 2015-08-30). Third-country sheep or goat: identified at the
holding of destination within 14 days of the border check, and before leaving; not required for an animal transported
directly to a national slaughterhouse making the checks and slaughtered within five days. Returns the last day, or
`none` if exempt. -/
def limiteIdentificacaoOvinoPaisTerceiro (diaControlo : Nat) (diretoMatadouroNacional : Bool) (diaAbate : Option Nat) :
    Option Nat :=
  match diretoMatadouroNacional, diaAbate with
  | true, some a => if within diaControlo 5 a then none else some (diaControlo + 14)
  | _, _ => some (diaControlo + 14)

/-! ## Annex III — pigs -/

/-- Source: DL 142/2006 [anexo3] art. 1 n.º 7 (vigor 2015-08-30). Pigs from intra-EU trade or third countries are
ear-tagged within 48 hours of arrival at the holding of destination (hours). -/
def limiteMarcacaoSuinoImportado (horaChegada : Nat) : Nat := horaChegada + 48

/-- Source: DL 142/2006 [anexo3] art. 1 n.º 8 (vigor 2015-08-30). Ear-tag characters at least 4 mm x 3 mm. -/
def caracterMarcaOk (a b : Nat) : Bool := decide (4 ≤ a) && decide (3 ≤ b)

/-- Source: DL 142/2006 [anexo3] art. 1 n.º 9 (vigor 2015-08-30). Tattoo characters at least 8 mm x 4 mm. -/
def caracterTatuagemOk (a b : Nat) : Bool := decide (8 ≤ a) && decide (4 ≤ b)

/-- Source: DL 142/2006 [anexo3] art. 1 n.ºs 3, 4 e 5 (vigor 2015-08-30). No pig leaves a holding, semen collection
centre or grouping centre without the country code and the mark of those premises (on the holding of birth: right ear,
before weaning at the latest). -/
def podeSairSuino (marcado codigoPais marcaInstalacao : Bool) : Bool := marcado && codigoPais && marcaInstalacao

/-- Source: DL 142/2006 [anexo3] art. 1 n.º 11 (vigor 2015-08-30). The holder must re-mark when the tag is lost or the
inscription or tattoo becomes illegible. -/
def deveRemarcar (perdaMarca ilegivel : Bool) : Bool := perdaMarca || ilegivel

/-! ## Registers of stocks and movements (RED): annex V art. 5, annex VI art. 3, decree "art. 3" -/

/-- Source: DL 142/2006 [anexo5] art. 5 n.º 1 (vigor 2009-02-08). Poultry holdings or production units of classes 1
and 2 keep a RED. -/
def redAvesObrigatorio (classe : Nat) : Bool := classe == 1 || classe == 2

/-- Source: DL 142/2006 [anexo6] art. 3 n.º 1 (vigor 2009-02-08). Leporid holdings or production units of classes 1 and
2 keep a RED. -/
def redLeporideosObrigatorio (classe : Nat) : Bool := classe == 1 || classe == 2

/-- Source: DL 142/2006 [anexo5] art. 5 n.º 1 (vigor 2009-02-08). Source: DL 142/2006 [anexo6] art. 3 n.º 1 (vigor
2009-02-08). Source: DL 142/2006 [decreto] art. 3 n.º 1 (vigor 2009-02-08). The RED is updated weekly: on day `hoje`
the last update must be at most seven days old. -/
def redAtualizado (ultimaAtualizacao hoje : Nat) : Bool := within ultimaAtualizacao 7 hoje

/-- Source: DL 142/2006 [anexo5] art. 5 n.º 3 (vigor 2009-02-08). Source: DL 142/2006 [anexo6] art. 3 n.º 4 (vigor
2009-02-08). Source: DL 142/2006 [decreto] art. 3 n.º 3 (vigor 2009-02-08). RED records are kept for three years. -/
def conservacaoRED (registo fim : Date) : Bool := decide (addMonths registo 36 ≤ fim)

end Law.Acts.DL_142_2006.P007
