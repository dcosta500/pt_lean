import Law.Penal.Especial

/-!
# Código Penal (DL 48/1995), special part — batch 003

Suicide propaganda, abortion, medical acts, brawl, slavery, sex-tourism travel, complaint in sexual crimes, honour,
and privacy. Every article is of `DL 48/1995 [corpo]`.

## Formalized
139, 140, 141, 142, 150, 151, 156, 159, 176-B, 178, 180, 181, 183, 185, 187, 190, 191, 192, 193, 194, 195, 196, 197.

## Modelling choices
* Frames, units (1 tick = 1/60 month; fines in days) and the aggravation operator `agg3` (+1/3 on both limits, fine
  days floored) come from `Law.Penal.Especial`. "Prisão até X" has the general minimum of 1 month and a fine without
  stated limits has the general 10 and 360 days (CP 41 n.º 1, CP 47 n.º 1).
* A function returns `none` when the article itself gives no penalty for those facts. It says nothing about other
  crimes. General grounds of exclusion (CP 31 ff.) are modelled only where the article names them.
* Judgments of fact ("seguros motivos", "ofensivo", "motivo não censurável", "violação das leges artis") are `Bool`
  inputs. "Se pena mais grave lhe não couber" is the input `penaMaisGrave`: a heavier penalty applies elsewhere.

## Readings
* 142 n.º 1: gestational age is in elapsed days and "nas primeiras n semanas" is `≤ 7 n`, because n.º 3 speaks of a
  pregnancy that "não excede as 10 semanas".
* 142 n.º 1 c): a non-viable fetus lifts the 24-week limit of c); it is not a separate ground.
* 142 n.º 2: the certificate is a separate formality (`certificacaoRegular`), not part of `naoPunivel`, because n.º 1
  does not list it among the conditions of non-punishability.
* 142 n.º 4 b): "após um período não inferior a três dias a contar da data da … consulta" allows delivery on day
  c + 3, or on day c + 4 if the third day must have ended (parameter `Contagem`).
* 142 n.ºs 5–7: whoever consents for the woman follows the form and timing of n.º 4; a court decision needs no signed document.
* 159 b): the intention "de a manter na situação prevista na alínea anterior" qualifies all the verbs of b).
* 180 n.ºs 2–4: the defence covers the imputation of facts, not value judgments ("a verdade da mesma imputação";
  181 n.º 2 says "Tratando-se da imputação de factos").
* 183 n.º 2: for offences through the media its frame replaces that of n.º 1.
* 197: when n.ºs 1 and 2 both apply the text does not say whether the two raises accumulate (parameter `acumula`).

## Findings
* `difusao192_sem_agravacao`, `difusao192a_desceu`: 197 n.º 2 omits 192, and 193 covers only "imagens, fotografias ou
  gravações". Facts of private life or written transcripts of conversations published in the media have no
  aggravation, and for 192 n.º 1 a) the maximum is below that of the text republished by Lei 59/2007. It depends on
  reading "gravações" as not covering written text.
* `importunacao_publica_ato_sexual_com_queixa`: 178 n.ºs 1 and 3: against a minor, 170 is prosecuted without
  complaint, while the more heavily punished 173, whose victim is always a minor, depends on one. CP 113 n.º 5 a) softens
  this, and the inversion may be a deliberate choice (consensual relations between adolescents).
* `cp_pode_cpp_determina`: 178 n.º 4 makes the provisional suspension discretionary; CPP 281 n.º 9 makes it
  mandatory for the same crimes and adds a condition. It depends on reading "determina" as a duty; the two can be
  reconciled by treating the CPP as mandatory within its conditions and the CP as a residual power.
* `so_176B_fora_das_penas_acessorias`: on a literal reading, the ranges in CP 69-B and 69-C ("163.º a 176.º-A e 176.º-C")
  skip 176-B.

## Other properties
`consulta_ate_dia`, `apos_24_semanas`, `aborto_agravado_abaixo_de_negligencia_grosseira`,
`imprensa_minimo_inferior`.

## Left out
* 142 n.º 8, the advisory opinion of other doctors; 142 n.º 9, the means of proving gestational age (it is an input).
* 187 n.º 2 b) imports only n.ºs 1 and 2 of CP 186, which are encoded in `dispensa187`.
* 179 is triaged: Lei 103/2015 revoked it.
-/

namespace Law.Acts.DL_48_1995.P003

open Law.Penal.Especial

/-- Same day `n` years later (29 February becomes 28 February in a common year). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- "se pena mais grave lhe não couber por força de outra disposição legal". -/
def subsidiaria (penaMaisGrave : Bool) (f : Frame) : Option Frame := if penaMaisGrave then none else some f

/-! ## 139 — propaganda do suicídio -/

structure Propaganda where
  /-- "propaganda ou publicidade de produto, objecto ou método preconizado como meio para produzir a morte" -/
  fazPropaganda : Bool
  adequadaAProvocarSuicidio : Bool
  medicoOuEnfermeiro : Bool
  incita : Bool
  /-- only gives information on medically assisted suicide, in accordance with n.º 3 of CP 135 -/
  apenasInformaSobreSuicidioAssistido : Bool
  pedidoExpresso : Bool

/-- Source: DL 48/1995 [corpo] art. 139 n.º 2 (vigor 1900-01-01). Doctor or nurse who only informs, on express request. -/
def informacaoNaoPunivel (p : Propaganda) : Bool :=
  p.medicoOuEnfermeiro && !p.incita && !p.fazPropaganda && p.apenasInformaSobreSuicidioAssistido && p.pedidoExpresso

/-- Source: DL 48/1995 [corpo] art. 139 n.ºs 1–2 (vigor 1900-01-01). Up to 2 years or a fine of up to 240 days. -/
def pena139 (p : Propaganda) : Option Frame :=
  if informacaoNaoPunivel p then none
  else if p.fazPropaganda && p.adequadaAProvocarSuicidio then some (upToF (yr 2) 240) else none

/-! ## 140 and 141 — aborto -/

/-- Source: DL 48/1995 [corpo] art. 140 n.ºs 1–2 (vigor 1900-01-01). Whoever makes a pregnant woman abort: 2 to 8 years
without her consent, up to 3 years with it. -/
def pena140Terceiro (consentimento : Bool) : Frame := if consentimento then upTo (yr 3) else rng (yr 2) (yr 8)

/-- Source: DL 48/1995 [corpo] art. 140 n.º 3 (vigor 1900-01-01). The pregnant woman who consents to an abortion by a
third party, or who makes herself abort by her own or another's act: up to 3 years. -/
def pena140Gravida (consentiuEmAbortoPorTerceiro seFezAbortar : Bool) : Option Frame :=
  if consentiuEmAbortoPorTerceiro || seFezAbortar then some (upTo (yr 3)) else none

structure Agravantes141 where
  /-- n.º 1: death or serious bodily harm of the woman results from the abortion or the means used -/
  morteOuOfensaGrave : Bool
  /-- n.º 2: the agent habitually performs abortions punishable under n.ºs 1 or 2 of the previous article -/
  habitual : Bool
  intencaoLucrativa : Bool

/-- Source: DL 48/1995 [corpo] art. 141 n.ºs 1–2 (vigor 1900-01-01). Both limits of the third party's penalty rise by one
third, once, if any of the circumstances is present. The pregnant woman's own penalty is not raised. -/
def pena141 (consentimento : Bool) (a : Agravantes141) : Frame :=
  if a.morteOuOfensaGrave || a.habitual || a.intencaoLucrativa then agg3 (pena140Terceiro consentimento)
  else pena140Terceiro consentimento

/-- A consented abortion that kills the woman is capped at 4 years, below homicide by gross negligence (5 years), unless
the homicide is punished in concurrence. Without consent the cap is 10 years and 8 months. -/
theorem aborto_agravado_abaixo_de_negligencia_grosseira (a : Agravantes141) (h : a.morteOuOfensaGrave = true) :
    (pena141 true a).hi = yr 4 ∧ (pena141 true a).hi < p137_2.f.hi ∧ (pena141 false a).hi = yr 10 + mo 8 := by
  simp only [pena141, h, Bool.true_or, if_true]
  decide

/-! ## 142 — interrupção da gravidez não punível -/

/-- Who gives the consent under n.ºs 5 to 7. -/
inductive Consentente
  | gravida | representanteLegal | tribunal
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 142 n.ºs 5–7 (vigor 2023-08-20). Under 16: the legal representative, or the court if
she has the discernment to oppose the representative's decision and does. From 16: herself if able to consent; if not,
the legal representative while a minor and the court once of age. -/
def quemConsente (idade : Nat) (capaz opoeSeComDiscernimento : Bool) : Consentente :=
  if idade < 16 then (if opoeSeComDiscernimento then .tribunal else .representanteLegal)
  else if capaz then .gravida
  else if idade < 18 then .representanteLegal else .tribunal

/-- The grounds of n.º 1. -/
inductive Alinea
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- The two readings of the reflection period of n.º 4 b). -/
inductive Contagem
  /-- delivery allowed on the third day after the consultation -/
  | aoTerceiroDia
  /-- delivery allowed once the third day has ended -/
  | findoOTerceiroDia
  deriving DecidableEq, Repr

/-- Facts of an intervention. All days are counted on the scale of gestational age (elapsed days of pregnancy). -/
structure Interrupcao where
  /-- day of the intervention -/
  dia : Nat
  porMedicoOuSobDirecao : Bool
  estabelecimentoReconhecido : Bool
  /-- a) "único meio de remover perigo de morte ou de grave e irreversível lesão" -/
  unicoMeio : Bool
  /-- b) "indicada para evitar perigo de morte ou de grave e duradoura lesão" -/
  indicada : Bool
  /-- c) "seguros motivos para prever que o nascituro virá a sofrer … de grave doença ou malformação congénita" -/
  doencaOuMalformacao : Bool
  fetoInviavel : Bool
  /-- d) pregnancy resulting from a crime against sexual freedom and self-determination -/
  resultaDeCrimeSexual : Bool
  /-- e) "por opção da mulher" -/
  porOpcao : Bool
  idade : Nat
  capaz : Bool
  opoeSeComDiscernimento : Bool
  /-- who actually gave consent, if anyone -/
  consentiu : Option Consentente
  /-- document signed by the pregnant woman or at her request (n.º 4), or by the legal representative who consents for her;
  not required of a court decision -/
  documentoAssinado : Bool
  diaDocumento : Nat
  /-- whether signing three days in advance was possible (n.º 4 a) "sempre que possível") -/
  antecedenciaPossivel : Bool
  /-- day of the first consultation intended to inform her decision, if held -/
  primeiraConsulta : Option Nat
  /-- day the document was delivered to the health establishment -/
  diaEntrega : Nat
  /-- n.º 8: consent cannot be obtained under n.ºs 4 to 7 -/
  impossivelObter : Bool
  urgente : Bool
  /-- n.º 8: the doctor, deciding in conscience, decides to intervene -/
  medicoDecide : Bool

/-- Source: DL 48/1995 [corpo] art. 142 n.º 1 a)–e) (vigor 2023-08-20). Ground and time limit: a) none, b) 12 weeks,
c) 24 weeks or none if the fetus is not viable, d) 16 weeks, e) 10 weeks. -/
def fundamento (x : Interrupcao) : Alinea → Bool
  | .a => x.unicoMeio
  | .b => x.indicada && decide (x.dia ≤ 7 * 12)
  | .c => x.doencaOuMalformacao && (decide (x.dia ≤ 7 * 24) || x.fetoInviavel)
  | .d => x.resultaDeCrimeSexual && decide (x.dia ≤ 7 * 16)
  | .e => x.porOpcao && decide (x.dia ≤ 7 * 10)

/-- Days that must separate the first consultation from the delivery of the document. -/
def Contagem.dias : Contagem → Nat
  | .aoTerceiroDia => 3
  | .findoOTerceiroDia => 4

/-- Source: DL 48/1995 [corpo] art. 142 n.º 4 (vigor 2023-08-20). Form and timing of consent. a) to d): signed, if possible
at least three days before the intervention. e): signed, and delivered by the moment of the intervention and after at least
three days of reflection counted from the first consultation. -/
def formaConsentimento (r : Contagem) (x : Interrupcao) : Alinea → Bool
  | .e => (x.consentiu == some .tribunal || x.documentoAssinado) && decide (x.diaEntrega ≤ x.dia) &&
      (match x.primeiraConsulta with
       | none => false
       | some c => decide (c + r.dias ≤ x.diaEntrega))
  | _ => (x.consentiu == some .tribunal || x.documentoAssinado) && decide (x.diaDocumento ≤ x.dia) &&
      (!x.antecedenciaPossivel || decide (x.diaDocumento + 3 ≤ x.dia))

/-- Source: DL 48/1995 [corpo] art. 142 n.ºs 4–8 (vigor 2023-08-20). Consent by the right person in the right form, or the
doctor's decision when consent cannot be obtained and the intervention is urgent. -/
def consentimentoValido (r : Contagem) (x : Interrupcao) (l : Alinea) : Bool :=
  (x.consentiu == some (quemConsente x.idade x.capaz x.opoeSeComDiscernimento) && formaConsentimento r x l) ||
  (x.impossivelObter && x.urgente && x.medicoDecide)

/-- Source: DL 48/1995 [corpo] art. 142 n.º 1 (vigor 2023-08-20). Not punishable: by or under a doctor, in an official or
recognised establishment, on one of the grounds and with the consent that ground requires. -/
def naoPunivel (r : Contagem) (x : Interrupcao) : Bool :=
  x.porMedicoOuSobDirecao && x.estabelecimentoReconhecido &&
  [Alinea.a, .b, .c, .d, .e].any fun l => fundamento x l && consentimentoValido r x l

structure Atestado where
  escritoEAssinadoAntes : Bool
  /-- signed by a doctor other than the one who performs or directs the intervention -/
  medicoDiferente : Bool
  comprovaCircunstancias : Bool
  comprovaAte10Semanas : Bool

/-- Source: DL 48/1995 [corpo] art. 142 n.ºs 2–3 (vigor 2023-08-20). Prior certificate by a different doctor; for e) it only
has to prove that the pregnancy does not exceed 10 weeks. -/
def certificacaoRegular (l : Alinea) (t : Atestado) : Bool :=
  t.escritoEAssinadoAntes && t.medicoDiferente &&
  (if l = .e then t.comprovaAte10Semanas else t.comprovaCircunstancias)

/-- After 24 weeks only a) or a non-viable fetus avoids punishment. -/
theorem apos_24_semanas (r : Contagem) (x : Interrupcao) (h : naoPunivel r x = true) (hd : 168 < x.dia) :
    x.unicoMeio = true ∨ (x.doencaOuMalformacao = true ∧ x.fetoInviavel = true) := by
  have h1 : ¬ x.dia ≤ 84 := by omega
  have h2 : ¬ x.dia ≤ 168 := by omega
  have h3 : ¬ x.dia ≤ 112 := by omega
  have h4 : ¬ x.dia ≤ 70 := by omega
  simp [naoPunivel, fundamento, h1, h2, h3, h4] at h
  rcases h.2 with h | h
  · exact .inl h.1
  · exact .inr h.1

/-- The reflection period shortens the 10 weeks: outside the urgent case of n.º 8, an interruption by the woman's choice needs
the first consultation by day 67 of the pregnancy (day 66 if the third day must have ended). -/
theorem consulta_ate_dia (r : Contagem) (x : Interrupcao) (hf : fundamento x .e = true)
    (hc : consentimentoValido r x .e = true) (hu : x.urgente = false) :
    ∃ c, x.primeiraConsulta = some c ∧ c + r.dias ≤ 70 := by
  simp only [consentimentoValido, hu, Bool.and_false, Bool.false_and, Bool.or_false, Bool.and_eq_true] at hc
  have hform := hc.2
  simp only [fundamento, Bool.and_eq_true, decide_eq_true_eq] at hf
  simp only [formaConsentimento, Bool.and_eq_true, decide_eq_true_eq] at hform
  cases hp : x.primeiraConsulta with
  | none => simp [hp] at hform
  | some c =>
    simp only [hp, decide_eq_true_eq] at hform
    exact ⟨c, rfl, by omega⟩

/-! ## 150 and 156 — intervenções e tratamentos médico-cirúrgicos -/

structure Intervencao where
  /-- doctor or other legally authorised person -/
  pessoaAutorizada : Bool
  /-- "com intenção de prevenir, diagnosticar, debelar ou minorar doença, sofrimento, lesão ou fadiga corporal, ou
  perturbação mental" -/
  finalidadeMedica : Bool
  /-- indicated according to the state of medical knowledge and experience -/
  indicada : Bool
  segundoLegesArtis : Bool
  /-- the breach of the leges artis creates danger to life or of serious harm to body or health -/
  criaPerigo : Bool

/-- Source: DL 48/1995 [corpo] art. 150 n.º 1 (vigor 1900-01-01). When a medical act is not an offence to physical integrity. -/
def naoEOfensaCorporal (i : Intervencao) : Bool :=
  i.pessoaAutorizada && i.finalidadeMedica && i.indicada && i.segundoLegesArtis

/-- Source: DL 48/1995 [corpo] art. 150 n.º 2 (vigor 1900-01-01). Breach of the leges artis that creates danger: up to 2 years
or a fine of up to 240 days, unless a heavier penalty applies. -/
def pena150 (i : Intervencao) (penaMaisGrave : Bool) : Option Frame :=
  if i.pessoaAutorizada && i.finalidadeMedica && !i.segundoLegesArtis && i.criaPerigo then
    subsidiaria penaMaisGrave (upToF (yr 2) 240)
  else none

/-- What the agent believed about the requirements of consent. -/
inductive Representacao
  | correta
  /-- false belief due to gross negligence -/
  | erroPorNegligenciaGrosseira
  /-- false belief without gross negligence -/
  | outroErro
  deriving DecidableEq, Repr

structure SemConsentimento where
  pessoaAutorizada : Bool
  finalidadeMedica : Bool
  consentimento : Bool
  /-- n.º 2 a): consent could only be obtained with a delay that implies danger to life or serious danger to body or health -/
  adiamentoPerigoso : Bool
  /-- n.º 2 b): consent was given for another intervention and this one proved medically necessary to avoid danger -/
  outraIntervencaoImposta : Bool
  /-- circumstances allow the safe conclusion that consent would be refused -/
  recusaSegura : Bool
  representacao : Representacao

/-- Source: DL 48/1995 [corpo] art. 156 n.º 2 (vigor 1900-01-01). a) or b), and in both cases no sure sign of refusal. -/
def dispensaConsentimento (s : SemConsentimento) : Bool :=
  (s.adiamentoPerigoso || s.outraIntervencaoImposta) && !s.recusaSegura

/-- Source: DL 48/1995 [corpo] art. 156 n.ºs 1–3 (vigor 1900-01-01). Treatment without the patient's consent: up to 3 years or a
fine; up to 6 months or 60 days if the agent misjudged the requirements of consent through gross negligence. Any other
error excludes intent (CP 16) and this article punishes no lesser negligence. -/
def pena156 (s : SemConsentimento) : Option Frame :=
  if !(s.pessoaAutorizada && s.finalidadeMedica) || s.consentimento || dispensaConsentimento s then none
  else match s.representacao with
    | .correta => some (upToM (yr 3))
    | .erroPorNegligenciaGrosseira => some (upToF (mo 6) 60)
    | .outroErro => none

/-- Source: DL 48/1995 [corpo] art. 156 n.º 4 (vigor 1900-01-01). Prosecution requires a complaint. -/
def procedimento156 (s : SemConsentimento) (queixa : Bool) : Bool := (pena156 s).isSome && queixa

/-! ## 151 — participação em rixa -/

/-- Source: DL 48/1995 [corpo] art. 151 n.ºs 1–2 (vigor 1900-01-01). Taking part in a brawl of two or more people that results in
death or serious bodily harm: up to 2 years or 240 days, unless the motive is not censurable (reacting to an attack,
defending another, separating the fighters). -/
def pena151 (pessoas : Nat) (resultaMorteOuOfensaGrave motivoNaoCensuravel : Bool) : Option Frame :=
  if 2 ≤ pessoas ∧ resultaMorteOuOfensaGrave = true ∧ motivoNaoCensuravel = false then some (upToF (yr 2) 240) else none

/-! ## 159 — escravidão -/

/-- Source: DL 48/1995 [corpo] art. 159 (vigor 1900-01-01). a) reducing a person to slavery, or b) alienating, ceding, acquiring
or seizing a person with the intention of keeping them in it: 5 to 15 years. -/
def pena159 (reduzAEscravo alienaCedeAdquireOuApossa intencaoDeManter : Bool) : Option Frame :=
  if reduzAEscravo || (alienaCedeAdquireOuApossa && intencaoDeManter) then some (rng (yr 5) (yr 15)) else none

/-! ## 176-B — viagens para turismo sexual com menores -/

structure Viagem where
  /-- organises, supplies, facilitates or advertises the trip -/
  organizaForneceFacilitaOuPublicita : Bool
  /-- knows it is meant for crimes against the sexual freedom and self-determination of a minor -/
  sabeDoFim : Bool
  atividadeProfissional : Bool
  intencaoLucrativa : Bool
  /-- the conduct is punished, and punitive power exercised, at the destination -/
  punidoNoDestino : Bool

/-- Source: DL 48/1995 [corpo] art. 176-B n.ºs 1–3 (vigor 2024-02-14). Up to 2 years, or 3 years if professional or for profit,
unless a heavier penalty applies. By n.º 3 `punidoNoDestino` plays no part. -/
def pena176B (v : Viagem) (penaMaisGrave : Bool) : Option Frame :=
  if v.organizaForneceFacilitaOuPublicita && v.sabeDoFim then
    subsidiaria penaMaisGrave (upTo (if v.atividadeProfissional || v.intencaoLucrativa then yr 3 else yr 2))
  else none

/-- Articles of the chapter on sexual crimes as (number, suffix), with suffix 1, 2, 3 for -A, -B, -C. -/
def artigoSexual (n s : Nat) : Bool := (163 ≤ n && n ≤ 175 && s == 0) || (n == 176 && s ≤ 3)

/-- Crimes that allow the accessory penalties of CP 69-B n.ºs 1–2 and CP 69-C n.ºs 1–3 (vigor 2024-03-01): "crime previsto nos
artigos 163.º a 176.º-A e 176.º-C". -/
def permitePenaAcessoria (n s : Nat) : Bool := (163 ≤ n && n ≤ 175 && s == 0) || (n == 176 && (s ≤ 1 || s == 3))

/-- **Finding.** On the literal wording of CP 69-B and 69-C, 176-B is the only crime of the chapter for which those accessory
bans (work with minors, having minors in one's care) are available. -/
theorem so_176B_fora_das_penas_acessorias (n s : Nat) (h : artigoSexual n s = true) :
    permitePenaAcessoria n s = false ↔ n = 176 ∧ s = 2 := by
  simp [artigoSexual, permitePenaAcessoria] at *
  omega

/-! ## 178 — queixa nos crimes sexuais -/

structure CrimeSexual where
  /-- article of the Código Penal -/
  artigo : Nat
  vitimaMenor : Bool
  /-- suicide or death of the victim results from the crime -/
  resultaSuicidioOuMorte : Bool

/-- Source: DL 48/1995 [corpo] art. 178 n.ºs 1, 3 (vigor 2023-10-01). Crimes of 163 to 165, 167, 168 and 170 need a complaint unless
committed against a minor or resulting in suicide or death; 173 needs one unless suicide or death results. -/
def dependeDeQueixa (c : CrimeSexual) : Bool :=
  ([163, 164, 165, 167, 168, 170].contains c.artigo && !c.vitimaMenor && !c.resultaSuicidioOuMorte) ||
  (c.artigo == 173 && !c.resultaSuicidioOuMorte)

/-- Source: DL 48/1995 [corpo] art. 178 n.º 2 (vigor 2023-10-01). For 163 and 164, when a complaint is needed, the public prosecutor
may start the case without one, if the victim's interest advises it, within one year of learning of the fact and of its
authors (`conhecimento` is the date both are known). -/
def mpPodeIniciar (c : CrimeSexual) (interesseDaVitima : Bool) (conhecimento inicio : Date) : Bool :=
  dependeDeQueixa c && (c.artigo == 163 || c.artigo == 164) && interesseDaVitima &&
  decide (conhecimento ≤ inicio) && decide (inicio ≤ addYears conhecimento 1)

structure Suspensao where
  /-- crime against the sexual freedom and self-determination of a minor -/
  crimeSexualDeMenor : Bool
  agravadoPeloResultado : Bool
  concordanciaJuiz : Bool
  concordanciaArguido : Bool
  /-- a similar measure was applied before for a crime of the same nature -/
  medidaAnterior : Bool
  /-- earlier conviction for a crime of the same nature -/
  condenacaoAnterior : Bool
  /-- the victim's interest, as weighed by the prosecutor, favours suspension -/
  interesseDaVitima : Bool

/-- Source: DL 48/1995 [corpo] art. 178 n.º 4 (vigor 2023-10-01). When the prosecutor may ("pode") order the suspension. -/
def podeSuspender (s : Suspensao) : Bool :=
  s.crimeSexualDeMenor && !s.agravadoPeloResultado && s.interesseDaVitima && s.concordanciaJuiz &&
  s.concordanciaArguido && !s.medidaAnterior

/-- Source: DL 48/1995 [corpo] art. 178 n.º 5 (vigor 2023-10-01). Admissible length of that suspension: up to five years. -/
def duracaoSuspensaoAdmissivel (s : Suspensao) (meses : Nat) : Bool := podeSuspender s && decide (meses ≤ 5 * 12)

/-- CPP 281 n.º 9 (DL 78/1987, vigor 2026-09-01): the prosecutor orders ("determina") the suspension in the same crimes, if there
was neither an earlier conviction (n.º 1 b)) nor an earlier suspension (n.º 1 c)) for a crime of the same nature. -/
def cppDeveSuspender (s : Suspensao) : Bool :=
  s.crimeSexualDeMenor && !s.agravadoPeloResultado && s.interesseDaVitima && s.concordanciaJuiz &&
  s.concordanciaArguido && !s.condenacaoAnterior && !s.medidaAnterior

/-- **Finding.** In every case where 178 n.º 4 leaves the suspension to the prosecutor's discretion, CPP 281 n.º 9 makes it
mandatory, except when there is an earlier conviction; and CPP 281 n.º 9 never applies outside 178 n.º 4. -/
theorem cp_pode_cpp_determina (s : Suspensao) :
    cppDeveSuspender s = true ↔ podeSuspender s = true ∧ s.condenacaoAnterior = false := by
  simp only [cppDeveSuspender, podeSuspender, Bool.and_eq_true, Bool.not_eq_true']
  constructor
  · rintro ⟨⟨h, hc⟩, hm⟩; exact ⟨⟨h, hm⟩, hc⟩
  · rintro ⟨⟨h, hm⟩, hc⟩; exact ⟨⟨h, hc⟩, hm⟩

/-- **Finding.** Without suicide or death, sexual harassment (170) of a minor is prosecuted without complaint, while a sexual act
with an adolescent (173), whose frames are heavier, depends on a complaint. CP 113 n.º 5 a) softens this: for a minor the
prosecutor may start the case within six months if the victim's interest advises it. -/
theorem importunacao_publica_ato_sexual_com_queixa :
    dependeDeQueixa ⟨170, true, false⟩ = false ∧ dependeDeQueixa ⟨173, true, false⟩ = true ∧
    dominates p173_1.f p170.f = true ∧ dominates p173_2.f p170.f = true ∧ p170.f.hi < p173_1.f.hi := by decide

/-! ## 180, 181, 183, 185, 187 — honra -/

/-- An offence to honour. -/
structure Ofensa where
  ofensivo : Bool
  /-- imputes a fact, even as a suspicion, or reproduces such an imputation; otherwise a value judgment or words -/
  facto : Bool
  interessesLegitimos : Bool
  provaVerdade : Bool
  /-- serious ground to believe the imputation true in good faith -/
  fundamentoSerioEmBoaFe : Bool
  /-- the circumstances imposed a duty to check the truth of the imputation, and it was not met -/
  faltouDeverInformacao : Bool
  /-- fact concerning the intimacy of private and family life -/
  intimidade : Bool
  /-- exercise of a right, fulfilment of a duty, or consent: CP 31 n.º 2 b), c), d) -/
  exclusaoIlicitude : Bool
  /-- 183 n.º 1 a): means or circumstances that make the offence easier to spread -/
  facilitaDivulgacao : Bool
  /-- 183 n.º 1 b): the agent knew the imputation was false -/
  conheciaFalsidade : Bool
  /-- 183 n.º 2 -/
  comunicacaoSocial : Bool

/-- Source: DL 48/1995 [corpo] art. 180 n.ºs 2–4 (vigor 1998-09-07). Defence for facts: legitimate interests, and proof of truth or
good faith; good faith falls if the duty of information was not met; no defence for facts of private and family life. -/
def defesa180 (o : Ofensa) : Bool :=
  o.facto && o.interessesLegitimos && (o.provaVerdade || (o.fundamentoSerioEmBoaFe && !o.faltouDeverInformacao)) &&
  !o.intimidade

/-- Not punishable under the defence of 180 or, whatever the fact, under CP 31 n.º 2 b) to d), which 180 n.º 3 reserves. -/
def justificada (o : Ofensa) : Bool := defesa180 o || o.exclusaoIlicitude

/-- Source: DL 48/1995 [corpo] art. 180 n.ºs 1–4 (vigor 1998-09-07). Defamation, addressed to a third party: up to 6 months or 240
days. -/
def pena180 (o : Ofensa) (dirigidaATerceiro : Bool) : Option Frame :=
  if o.ofensivo && dirigidaATerceiro && !justificada o then some (upToF (mo 6) 240) else none

/-- Source: DL 48/1995 [corpo] art. 181 n.ºs 1–2 (vigor 1998-09-07). Insult, addressed to the victim: up to 3 months or 120 days;
the defence of the previous article applies to the imputation of facts. -/
def pena181 (o : Ofensa) (dirigidaAVitima : Bool) : Option Frame :=
  if o.ofensivo && dirigidaAVitima && !justificada o then some (upToF (mo 3) 120) else none

/-- Source: DL 48/1995 [corpo] art. 183 n.º 2 (vigor 1900-01-01). Through the media: up to 2 years or a fine of at least 120 days. -/
def molduraImprensa : Frame := ⟨minPrison, yr 2, some (120, fineMaxRule)⟩

/-- Source: DL 48/1995 [corpo] art. 183 n.ºs 1–2 (vigor 1900-01-01). Penalty of an offence with base frame `base`: the media frame; or
both limits raised by one third if the offence is easier to spread or is a fact known to be false; or the base. -/
def pena183 (o : Ofensa) (base : Frame) : Frame :=
  if o.comunicacaoSocial then molduraImprensa
  else if o.facilitaDivulgacao || (o.facto && o.conheciaFalsidade) then agg3 base else base

/-- A calumny spread by other means has a minimum of 1 month and 10 days of prison; the same calumny in the media has the general
minimum of 1 month, although its maximum is higher. -/
theorem imprensa_minimo_inferior (o : Ofensa) (hs : o.comunicacaoSocial = false) (hf : o.facto = true)
    (hc : o.conheciaFalsidade = true) :
    (pena183 { o with comunicacaoSocial := true } (upToF (mo 6) 240)).lo < (pena183 o (upToF (mo 6) 240)).lo ∧
    (pena183 o (upToF (mo 6) 240)).hi < (pena183 { o with comunicacaoSocial := true } (upToF (mo 6) 240)).hi := by
  simp only [pena183, hs, hf, hc, Bool.and_true, Bool.or_true, if_true]
  decide

/-- Source: DL 48/1995 [corpo] art. 185 n.ºs 1–3 (vigor 1998-09-07). Serious offence to the memory of a deceased person: up to 6 months
or 240 days, with the defence of 180 and the aggravations of 183; not punishable once more than 50 years have passed since the
death. `o.ofensivo` is "ofender gravemente". -/
def pena185 (o : Ofensa) (falecimento facto : Date) : Option Frame :=
  if o.ofensivo && !justificada o && !decide (addYears falecimento 50 < facto) then
    some (pena183 o (upToF (mo 6) 240))
  else none

structure OfensaInstitucional where
  /-- states or spreads facts -/
  afirmaOuPropala : Bool
  inveridicos : Bool
  /-- has grounds to believe them true in good faith -/
  fundamentoEmBoaFe : Bool
  /-- capable of harming the credibility, prestige or trust due to the target -/
  capazDeOfender : Bool
  /-- body or service exercising public authority, legal person, institution or corporation -/
  alvoInstitucional : Bool
  facilitaDivulgacao : Bool
  conheciaFalsidade : Bool
  comunicacaoSocial : Bool

/-- Source: DL 48/1995 [corpo] art. 187 n.ºs 1, 2 a) (vigor 2007-09-15). Untrue facts that can harm the credibility of an institution,
without good-faith grounds: up to 6 months or 240 days, with the aggravations of 183. -/
def pena187 (o : OfensaInstitucional) : Option Frame :=
  if o.afirmaOuPropala && o.inveridicos && !o.fundamentoEmBoaFe && o.capazDeOfender && o.alvoInstitucional then
    some (if o.comunicacaoSocial then molduraImprensa
      else if o.facilitaDivulgacao || o.conheciaFalsidade then agg3 (upToF (mo 6) 240) else upToF (mo 6) 240)
  else none

inductive Dispensa
  | obrigatoria | facultativa | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 187 n.º 2 b) (vigor 2007-09-15). Waiver of penalty: mandatory if the agent explains the offence in
court and the offended party accepts it as satisfactory; optional if unlawful or reprehensible conduct of that party provoked it. -/
def dispensa187 (esclareceuEmJuizo aceiteComoSatisfatorio provocadaPeloOfendido : Bool) : Dispensa :=
  if esclareceuEmJuizo && aceiteComoSatisfatorio then .obrigatoria
  else if provocadaPeloOfendido then .facultativa else .nenhuma

/-! ## 190 to 197 — reserva da vida privada -/

structure Domicilio where
  semConsentimento : Bool
  introduzSe : Bool
  permaneceAposIntimacao : Bool
  /-- n.º 2: phones the home or the mobile phone -/
  telefona : Bool
  intencaoDePerturbar : Bool
  noiteOuLugarErmo : Bool
  violenciaOuAmeaca : Bool
  /-- use of a weapon, or break-in, climbing or false key -/
  armaArrombamentoEscalamentoOuChaveFalsa : Bool
  pessoas : Nat

/-- Source: DL 48/1995 [corpo] art. 190 n.ºs 1–3 (vigor 2007-09-15). Entering a home without consent, or staying after being told to
leave: up to 1 year or 240 days, and up to 3 years or a fine in the circumstances of n.º 3. Disturbing phone calls: the penalty
of n.º 1, never that of n.º 3. -/
def pena190 (d : Domicilio) : Option Frame :=
  if d.semConsentimento && d.introduzSe || d.permaneceAposIntimacao then
    some (if d.noiteOuLugarErmo || d.violenciaOuAmeaca || d.armaArrombamentoEscalamentoOuChaveFalsa ||
        decide (3 ≤ d.pessoas) then upToM (yr 3) else upToF (yr 1) 240)
  else if d.telefona && d.intencaoDePerturbar then some (upToF (yr 1) 240) else none

/-- The places of 191. -/
inductive LugarVedado
  /-- "pátios, jardins ou espaços vedados anexos a habitação" -/
  | anexoAHabitacao
  /-- "barcos ou outros meios de transporte" -/
  | meioDeTransporte
  /-- "lugar vedado e destinado a serviço ou a empresa públicos, a serviço de transporte ou ao exercício de profissões" -/
  | servicoOuProfissao
  /-- "qualquer outro lugar vedado e não livremente acessível ao público" -/
  | outroVedado
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 191 (vigor 1900-01-01). Entering or staying in one of these places without consent or authorisation
of whoever is entitled to give it: up to 3 months or 60 days. `none` is any other place. -/
def pena191 (lugar : Option LugarVedado) (entraOuPermanece autorizado : Bool) : Option Frame :=
  if lugar.isSome && entraOuPermanece && !autorizado then some (upToF (mo 3) 60) else none

/-- The conducts of 192 n.º 1. -/
inductive Devassa
  /-- a) intercepting, recording, using or disclosing a conversation, call, e-mail or detailed billing -/
  | comunicacoes
  /-- b) capturing or disclosing images of people or of intimate objects or spaces -/
  | imagem
  /-- c) secretly observing or listening to people in a private place -/
  | observar
  /-- d) disclosing facts of private life or serious illness -/
  | divulgarFactos
  deriving DecidableEq, Repr

/-- Frames of 192 n.º 1. -/
def moldura192 : Devassa → Frame
  | .comunicacoes | .observar => upToF (yr 1) 240
  | .imagem | .divulgarFactos => upToM (yr 3)

/-- Source: DL 48/1995 [corpo] art. 192 n.ºs 1–2 (vigor 2023-06-01). Without consent and with intent to intrude on private life: a) and c)
up to 1 year or 240 days, b) and d) up to 3 years or a fine; d) is not punishable as an adequate means to a legitimate and
relevant public interest. -/
def pena192 (d : Devassa) (semConsentimento intencaoDeDevassar meioAdequadoInteressePublico : Bool) : Option Frame :=
  if semConsentimento && intencaoDeDevassar && !(d == .divulgarFactos && meioAdequadoInteressePublico) then
    some (moldura192 d) else none

/-- What is spread, for 193. -/
inductive Conteudo
  | imagens | fotografias | gravacoes
  /-- words: written facts, transcripts, billing data -/
  | texto
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 193 (vigor 2023-06-01). Spreading, or helping to spread, through the media, the Internet or other
general means, without consent, images, photographs or recordings that intrude on private life: up to 5 years. -/
def pena193 (c : Conteudo) (semConsentimento difusaoGeneralizada devassaVidaPrivada : Bool) : Option Frame :=
  if c != .texto && semConsentimento && difusaoGeneralizada && devassaVidaPrivada then some (upTo (yr 5)) else none

/-- The conducts of 194. -/
inductive Correspondencia
  /-- n.º 1: opens a closed parcel, letter or other writing not addressed to the agent -/
  | abrir
  /-- n.º 1: learns its content by technical means -/
  | conhecerPorProcessosTecnicos
  /-- n.º 1: prevents the addressee from receiving it -/
  | impedirRececao
  /-- n.º 2: intrudes on or learns the content of a telecommunication -/
  | telecomunicacao
  /-- n.º 3: discloses the content of any of these -/
  | divulgarConteudo
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 194 n.ºs 1–3 (vigor 1900-01-01). Any of these conducts (`some`), without consent: up to 1 year or 240
days. -/
def pena194 (conduta : Option Correspondencia) (semConsentimento : Bool) : Option Frame :=
  if conduta.isSome && semConsentimento then some (upToF (yr 1) 240) else none

/-- Source: DL 48/1995 [corpo] art. 195 (vigor 1900-01-01). Revealing, without consent, another's secret learned through one's status,
trade, job, profession or art: up to 1 year or 240 days. -/
def pena195 (revela semConsentimento conhecidoPelaProfissao : Bool) : Option Frame :=
  if revela && semConsentimento && conhecidoPelaProfissao then some (upToF (yr 1) 240) else none

/-- Source: DL 48/1995 [corpo] art. 196 (vigor 1900-01-01). Exploiting, without consent, a secret about another's commercial, industrial,
professional or artistic activity learned in the same way, and thereby causing loss to another person or to the State: up to 1
year or 240 days. -/
def pena196 (aproveitaSe semConsentimento segredoDeAtividade conhecidoPelaProfissao causaPrejuizo : Bool) :
    Option Frame :=
  if aproveitaSe && semConsentimento && segredoDeAtividade && conhecidoPelaProfissao && causaPrejuizo then
    some (upToF (yr 1) 240) else none

/-- Source: DL 48/1995 [corpo] art. 197 n.ºs 1–2 (vigor 2023-06-01). One third on both limits. n.º 1 (190, 191, 192, 194, 195): the fact is
committed for reward or enrichment or to cause loss. n.º 2 (190, 191, 194, 195): it is committed through the media, the Internet
or other general means. `acumula`: whether two raises apply when both numbers do. -/
def pena197 (acumula : Bool) (artigo : Nat) (lucroOuPrejuizo difusaoGeneralizada : Bool) (base : Frame) : Frame :=
  let n1 := [190, 191, 192, 194, 195].contains artigo && lucroOuPrejuizo
  let n2 := [190, 191, 194, 195].contains artigo && difusaoGeneralizada
  if n1 && n2 && acumula then agg3 (agg3 base) else if n1 || n2 then agg3 base else base

/-- CP 197 as republished by Lei 59/2007 [anexo] (later versions before Lei 26/2023 are not in the DB): the penalties of 190 to 195 rise by one third if the fact is
committed a) for reward, enrichment or loss, or b) "Através de meio de comunicação social". -/
def pena197De2007 (artigo : Nat) (lucroOuPrejuizo comunicacaoSocial : Bool) (base : Frame) : Frame :=
  if 190 ≤ artigo ∧ artigo ≤ 195 ∧ (lucroOuPrejuizo || comunicacaoSocial) = true then agg3 base else base

/-- **Finding.** Private facts or conversations published in words: 193 does not apply, and 197 leaves the penalty of 192 as it is
without publication. (194 n.º 3 may apply in concurrence when the content came from correspondence or a telecommunication.)
The same publication does raise the penalty for breach of secrecy (195). -/
theorem difusao192_sem_agravacao (acumula : Bool) (d : Devassa) :
    pena193 .texto true true true = none ∧ pena197 acumula 192 false true (moldura192 d) = moldura192 d ∧
    pena197 acumula 195 false true (upToF (yr 1) 240) = ⟨mo 1 + 20, yr 1 + mo 4, some (13, 320)⟩ := by
  refine ⟨rfl, ?_, ?_⟩ <;> cases acumula <;> first | rfl | (cases d <;> rfl)

/-- **Finding.** For a conversation published in words in the media (192 n.º 1 a)) the maximum is lower than in the 2007 text: 1 year or 240
days instead of 1 year and 4 months or 320 days (the base frame of a) is the same in both). -/
theorem difusao192a_desceu (acumula : Bool) :
    pena197De2007 192 false true (upToF (yr 1) 240) = ⟨mo 1 + 20, yr 1 + mo 4, some (13, 320)⟩ ∧
    pena197 acumula 192 false true (moldura192 .comunicacoes) = ⟨mo 1, yr 1, some (10, 240)⟩ := by
  cases acumula <;> decide

end Law.Acts.DL_48_1995.P003
