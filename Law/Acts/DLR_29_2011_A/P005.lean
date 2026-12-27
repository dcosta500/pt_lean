import Law.Common
import Law.Prazos.Suspensos

/-!
# Decreto Legislativo Regional n.º 29/2011/A (resíduos, Açores) — batch 005

## Formalized
Articles formalized (context `decreto`): 229 (n.º 1 to 5 and 7), 230 (n.º 1 to 4), 231, 235, 237 (n.º 1 to 5), 238 n.º 1,
239, 241, 246.
Nothing is triaged: every article of the batch has a decidable condition, deadline, amount or classification.

## Modelling choices and readings
* Art. 229 n.º 1 to 4: the lettered items are kept as data (`Entry`: paragraph, letter, statute wording; sub-items i) to ix)
  of n.º 1 f) are folded into the wording of f)). The wording was split mechanically from the DB text; theorems below
  check the lettering is gapless (a, b, …, z, aa, bb, …) and has no duplicates, so no item was lost or merged.
  `classify` says leve / grave / muito grave for n.º 1 to 3 and `outras` for n.º 4 ("Constituem, ainda, contra-ordenações",
  which has no gravity label; the frames for them are in n.º 5).
* Art. 229 n.º 5: frames are given only for the n.º 4 offences (the frames for n.º 1 to 3 come from the general
  environmental regime, which is not in this article and is not encoded). Amounts in cents. Item q) is covered both by
  a)/b) ("as contra-ordenações tipificadas no número anterior") and by c) ("no caso previsto na alínea q)"). Default
  reading (`qSpecialis = true`): c) is the special rule and replaces a)/b) for q), whatever the kind of person.
  The other reading (`qSpecialis = false`) applies a)/b) to q) as to any n.º 4 item and leaves c) with no effect.
  `q_readings_differ` and `q_special_dominates_general` give the exact differences.
* Art. 229 n.º 7: "a elevação não [deve] exceder um terço do limite máximo": new maximum = min(benefit, max + max/3), with
  integer division truncating to a cent. Applies when the calculable benefit exceeds the maximum and "não existirem outros
  meios de o eliminar" (Bool input). It is generic in the maximum because the article states it for every frame.
* Art. 229 n.º 6 (tentativa e negligência "nos termos da lei geral") is a reference and is not encoded.
* Art. 230 n.º 1 and 2: that the gravity "justifique" and the sanction is "adequada" / "necessário" are Bool inputs. N.º 3:
  the four sanctions are available only for breaches of Reg. (CE) 1069/2009 or of título III, and only when, in view of
  gravity and guilt, the authority decides so (Bool input). N.º 4: b) to d) last at most two years from the final
  conviction, encoded as the last day `addYears decision 2` (same month and day two years later), counted inclusive.
* Art. 231 n.º 2: "no prazo de 20 dias a contar da sua notificação": payment on day 20 is on time;
  days are an input. N.º 3: the bond covers unpaid costs up to its amount; the remainder is
  collected as in n.º 2. Here and in art. 241 n.º 2 the days are an input: passing an end from a
  Sunday or holiday (CC art. 279 e)) is for whoever counts them.
* Art. 235 / 237 / 246: "entrada em vigor" is computed from art. 246: the 30th working day after the
  publication day (the day of publication is not counted), in the national calendar; the holidays of
  the Azores and the municipal ones are not in it. A year / six months "após" is the same day of the
  month later, clamped to the last day of the month. The year of art. 235 is a deadline for an act
  and passes from a Sunday or holiday (CC art. 279 e)); the six months of art. 237 n.º 5 are a lapse
  and do not move. The fixed dates of art. 237 n.os 3 and 4, 238 and 239 do not move either: they
  are working days, except 30 June 2012, a Saturday, which art. 279 e) leaves where it is.
* Art. 235 vigor 2016-10-07: the text in force says "no prazo máximo de um ano contado daquela data".
* Art. 237 n.º 1: licences "emitidas ou outorgadas até à data de entrada em vigor" include the day itself. N.º 2 the
  calendar is set by the authority only "no caso de serem necessárias alterações" (Bool input). N.º 3, 4: "até" is inclusive.
  N.º 4 has no deadline stated for islands with 5000 or more residents; none is invented. N.º 5: licences lapse at
  the date six months after entry into force (`addMonths`), not before.
* Art. 238 n.º 1: percentages of the baseline in tonnes (integer), "devem ser reduzidos para 50 %" read as landfilled
  quantity ≤ 50 % of the baseline by the deadline. Baseline year: 1995 if standardized Eurostat data exist for it, else the
  latest earlier year that has such data (a reading: the statute's "ou" could also let the Region choose).
* Art. 239: shares are computed on tonnes already net of the excluded materials of LER 17 05 04 (b).

## Findings
None. (The double coverage of 229 n.º 4 q) is resolved by the special-rule reading, so it is recorded as a reading.)

## Left out
Art. 229 n.º 6; art. 237 n.º 6 (notification duty of an authority, no decidable condition); art. 238 n.º 2 (monitoring
by the environmental authority); the content of the Decreto-Lei 57/76
and of the Código da Estrada is not.
-/

namespace Law.Acts.DLR_29_2011_A.P005

open Law
open Law.Prazos (passaFim calendario addC)

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day of the month `n` months later, clamped to the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 246: entry into force -/

/-- Source: DLR 29/2011/A [decreto] art. 246 (vigor 1900-01-01). Entry into force: 30 working days
after the publication date. -/
def entryInForce (publication : Date) : Date :=
  Date.ofDays (addC calendario.biz publication.toDays 30)

/-- The diploma was published on 2011-11-16 (DR n.º 220/2011, Série I). -/
def publication : Date := ⟨2011, 11, 16⟩

/-- 1 and 8 December 2011 do not count, so the diploma enters into force on 2011-12-30. -/
theorem entry_date : entryInForce publication = ⟨2011, 12, 30⟩ := by
  decide +kernel

/-! ## Art. 229: classification of contra-ordenações -/

/-- One lettered item of art. 229 n.º 1 to 4. -/
structure Entry where
  para : Nat
  letter : String
  text : String
  deriving Repr

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1 (vigor 1900-01-01). Items a) to z). -/
def leveItemsAtoZ : List Entry := [
  ⟨1, "a", "A não separação na origem, pelo produtor de resíduos, dos resíduos produzidos, de forma a promover a sua valorização por fluxos e fileiras, em violação do disposto no n.º 5 do artigo 11.º"⟩,
  ⟨1, "b", "O incumprimento do envio do plano interno de prevenção e gestão de resíduos à entidade competente, conforme previsto nos n.os 2 e 3 do artigo 38.º"⟩,
  ⟨1, "c", "O não cumprimento da obrigação de ter o plano interno de prevenção e gestão de resíduos disponível na instalação de produção de resíduos, em violação do disposto no n.º 4 do artigo 38.º"⟩,
  ⟨1, "d", "A entrega de resíduos a entidades ou operadores não licenciados ou não concessionados para a sua gestão"⟩,
  ⟨1, "e", "O não cumprimento, pelo operador de gestão de resíduos, dos objectivos e das obrigações de serviço público fixados pela ERSARA e pela autoridade ambiental"⟩,
  ⟨1, "f", "A realização de operações de gestão de resíduos em desconformidade com as normas técnicas aplicáveis a que se refere o capítulo ii do título ii, nomeadamente: i) A violação do disposto no artigo 32.º; ii) A violação dos requisitos a que se refere o artigo 33.º; iii) A violação dos requisitos a que se refere o artigo 36.º; iv) A violação do disposto no artigo 40.º; v) A violação do disposto no artigo 41.º; vi) A violação do disposto no n.º 1 do artigo 42.º; vii) A violação do disposto nos n.os 1 e 2 artigo 44.º; viii) A falta de envio do plano interno de prevenção e gestão de resíduos à autoridade ambiental, nos termos do n.º 2 do artigo 45.º; ix) A violação das normas de armazenamento e acondicionamento de resíduos hospitalares previstas no artigo 47.º"⟩,
  ⟨1, "g", "A não entrega, pelo titular, do respectivo alvará de licença junto da entidade licenciadora, nas situações de caducidade, revogação e suspensão da licença e de suspensão ou cessação voluntárias do exercício da actividade, nos termos e prazos previstos no presente diploma"⟩,
  ⟨1, "h", "O não preenchimento dentro do prazo ou o preenchimento incorrecto ou incompleto dos mapas de registo no SRIR, bem como de outra informação prestada junto do referido sistema, de acordo o estipulado no capítulo v do título ii"⟩,
  ⟨1, "i", "Não efectuar o registo de dados sobre a produção de resíduos de construção e demolição ou não manter o registo de dados sobre resíduos de construção e demolição conjuntamente com o livro de obra nos termos do disposto na alínea e) do artigo 52.º"⟩,
  ⟨1, "j", "A alteração do plano de prevenção e gestão de resíduos de construção e demolição, em violação do disposto no n.º 6 do artigo 53.º"⟩,
  ⟨1, "k", "A não disponibilização do plano de prevenção e gestão de resíduos de construção e demolição, nos termos definidos no n.º 7 do artigo 53.º"⟩,
  ⟨1, "l", "A não emissão de certificado de aceitação, nos termos do disposto no n.º 3 do artigo 69.º"⟩,
  ⟨1, "m", "O não cumprimento da obrigação de emitir um comprovativo de recepção ou de verificar a conformidade da documentação, nos termos do disposto no n.º 4 do artigo 69.º"⟩,
  ⟨1, "n", "O não cumprimento da obrigação de conservar as amostras e os resultados das respectivas análises, nos termos do disposto no n.º 5 do artigo 69.º"⟩,
  ⟨1, "o", "O não cumprimento das obrigações relativas à direcção da exploração do aterro previstas no n.º 1 do artigo 72.º"⟩,
  ⟨1, "p", "O não cumprimento das obrigações relativas à formação e actualização profissional prevista no n.º 2 do artigo 72.º"⟩,
  ⟨1, "q", "O não cumprimento da obrigação de comunicar a interrupção de exploração do aterro prevista no n.º 1 do artigo 74.º"⟩,
  ⟨1, "r", "O não cumprimento da obrigação de fazer prova da existência do seguro, nos termos do disposto no n.º 2 do artigo 94.º"⟩,
  ⟨1, "s", "O não cumprimento, por parte do notificador, da obrigação de informação às autoridades competentes de destino, de expedição e de trânsito da alteração de itinerário, nos termos do disposto no § 1.º do n.º 2 do artigo 13.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "t", "O não cumprimento, pela instalação que efectue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de fornecer ao notificador e às autoridades competentes envolvidas confirmação escrita da recepção dos resíduos, nos termos do disposto na alínea c) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "u", "O não cumprimento, pela instalação que efectue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de indicação da confirmação referida na alínea c) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, no documento de acompanhamento"⟩,
  ⟨1, "v", "O não cumprimento, pela instalação que efectue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de envio de cópia do documento de acompanhamento ao notificador e às autoridades competentes envolvidas, nos termos do disposto na alínea d) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho de 14 de Junho"⟩,
  ⟨1, "w", "A não obtenção, pela instalação que efectue uma operação intermédia de valorização ou de eliminação de resíduos, de certificado emitido pela instalação que efectue uma operação subsequente, nos termos do disposto na alínea e) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "x", "O não cumprimento, pela instalação que efectue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de envio de cópia dos certificados ao notificador e às autoridades competentes envolvidas, nos termos do disposto no § 2.º da alínea e) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "y", "O não cumprimento, pelo notificador, das obrigações relativas aos documentos de acompanhamento devidas após a autorização de uma transferência, nos termos do disposto nas alíneas a) e b) do artigo 16.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "z", "O não cumprimento, pelo transportador, da obrigação de fazer acompanhar cada transporte de resíduos dos documentos referidos na alínea c) do artigo 16.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
]

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1 (vigor 1900-01-01). Items aa) to nn). -/
def leveItemsAAtoNN : List Entry := [
  ⟨1, "aa", "O não cumprimento, pela instalação de destino de resíduos, da confirmação por escrito da recepção de resíduos, nos termos do disposto na alínea d) do artigo 16.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "bb", "A transferência de resíduos referidos nos n.os 2 e 4 do artigo 3.º do Regulamento sem cumprimento dos requisitos de informação referidos no artigo 18.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "cc", "O não cumprimento, pelo notificador, pelo destinatário e pela instalação que recebe os resíduos, da obrigação de conservação de documentos e informações, nos termos do disposto no artigo 20.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "dd", "O não cumprimento, pelo notificador, de facto ou de direito, da obrigação de preenchimento de novo documento de acompanhamento, nos termos do disposto no n.º 4 do artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "ee", "O não cumprimento, pelo notificador, da obrigação de apresentação às autoridades competentes envolvidas de traduções autenticadas nos termos do disposto no n.º 2 do artigo 27.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "ff", "O não cumprimento, pelo transportador, da obrigação de entrega de cópia do documento de acompanhamento, nos termos do disposto na alínea c) do n.º 3 do artigo 35.º, na alínea b) do n.º 3 do artigo 38.º ou na alínea c) do n.º 3 do artigo 42.º, todos do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨1, "gg", "A colocação no mercado, pelo embalador ou importador, de produtos embalados sem que a gestão das respectivas embalagens ou resíduos de embalagens tenha sido assegurada nos termos do disposto no artigo 182.º"⟩,
  ⟨1, "hh", "A recusa de aceitação de embalagens usadas, bem como a recusa de reembolso do depósito devido por parte do distribuidor de produtos embalados, nos casos em que essa aceitação é obrigatória, de acordo com o estipulado nas portarias previstas no artigo 183.º, que estabelecem as regras de funcionamento dos sistemas de consignação e integração"⟩,
  ⟨1, "ii", "O incumprimento das obrigações constantes da portaria prevista no artigo 182.º"⟩,
  ⟨1, "jj", "A falta de marcação ou marcação abusiva de embalagens abrangidas pelo presente diploma com o símbolo que lhes for aplicável, nos termos do disposto no artigo 188.º"⟩,
  ⟨1, "kk", "A colocação no mercado, pelo embalador ou importador, de produtos embalados sem respeito pelos requisitos de embalagem aos quais se refere o artigo 191.º"⟩,
  ⟨1, "ll", "A queima de qualquer tipologia de resíduos não perigosos a céu aberto, em violação dos princípios enunciados nos artigos 10.º a 12.º e 14.º"⟩,
  ⟨1, "mm", "O incumprimento das regras sobre transporte, previstas nos artigos 59.º a 60.º"⟩,
  ⟨1, "nn", "A deposição de resíduos em espaço público por pessoas singulares ou colectivas"⟩
]

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1 (vigor 1900-01-01). Items of n.º 1 by letter, with the statute wording. -/
def leveItems : List Entry :=
  leveItemsAtoZ ++ leveItemsAAtoNN

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 (vigor 1900-01-01). Items a) to z). -/
def graveItemsAtoZ : List Entry := [
  ⟨2, "a", "O abandono ou a descarga de resíduos não perigosos em instalações ou locais não licenciados para a realização de operações de gestão de resíduos"⟩,
  ⟨2, "b", "O incumprimento, pelo operador de gestão de resíduos, das medidas impostas pela entidade licenciadora ou pela concedente, adequadas à eliminação, minimização ou compensação de efeitos negativos para a saúde pública, para a segurança do público em geral ou para o ambiente, resultantes da operação de gestão de resíduos licenciada ou concessionada"⟩,
  ⟨2, "c", "O incumprimento do dever de assegurar a gestão dos resíduos, a quem, nos termos previstos no artigo 12.º, caiba essa responsabilidade, com a excepção da situação prevista na alínea a) do número seguinte"⟩,
  ⟨2, "d", "O não cumprimento da obrigação de assegurar, na obra ou em local afecto à mesma, a triagem de resíduos de construção e demolição ou o seu encaminhamento para operador de gestão licenciado, em violação do disposto no artigo 51.º"⟩,
  ⟨2, "e", "A realização de operações de triagem e fragmentação de resíduos de construção e demolição em instalações que não observem os requisitos técnicos a que estão obrigadas nos termos do disposto no artigo 51.º"⟩,
  ⟨2, "f", "A inexistência na obra de um sistema de acondicionamento em violação do disposto na alínea b) do artigo 52.º"⟩,
  ⟨2, "g", "A manutenção de resíduos de construção e demolição no local da obra após a sua conclusão ou a manutenção de resíduos de construção e demolição perigosos na obra por prazo superior a três meses, em violação do disposto na alínea d) do artigo 52.º"⟩,
  ⟨2, "h", "O não cumprimento das obrigações relativas à transferência de resíduos por via marítima, previstas no artigo 56.º do presente diploma"⟩,
  ⟨2, "i", "O não cumprimento, pela instalação que efectue uma operação intermédia de valorização ou eliminação de resíduos, da obrigação de efectuar nova notificação, nos termos do disposto na alínea f) do artigo 15.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "j", "A falta de emissão, pela instalação de valorização não intermédia ou de eliminação, do certificado de conclusão da operação, nos termos do disposto na alínea e) do artigo 16.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "k", "O não cumprimento, pelo notificador, da obrigação de efectuar nova notificação quando exigível pelas autoridades competentes envolvidas nos termos do disposto no artigo 17.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "l", "A transferência de resíduos referidos nos n.os 2 e 4 do artigo 3.º do Regulamento sem os documentos de acompanhamento exigidos no artigo 18.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "m", "A violação da proibição de mistura de resíduos durante a transferência prevista no artigo 19.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "n", "O não cumprimento pelo notificador da obrigação de retoma de resíduos quando a transferência de resíduos não possa ser concluída como previsto, nos termos do disposto no artigo 22.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "o", "O não cumprimento, pelo notificador identificado de acordo com a hierarquia estabelecida no n.º 15 do artigo 2.º do Regulamento, da obrigação de efectuar nova notificação nos termos do disposto nos n.os 4 e 5 do artigo 22.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "p", "A falta de apresentação, pelo notificador inicial, de um pedido devidamente fundamentado e de novo documento de acompanhamento, quando exigível nos termos dos n.os 6 e 7 do artigo 22.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "q", "O não cumprimento da obrigação de retoma no prazo de 30 dias ou no prazo acordado pelas autoridades competentes envolvidas, nos termos do disposto no § 2.º do n.º 2 do artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "r", "O não cumprimento pelo notificador de facto ou de direito da obrigação de efectuar nova notificação ou de apresentação de pedido devidamente fundamentado quando exigível nos termos do disposto no § 3.º do n.º 2 do artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "s", "O não cumprimento das obrigações previstas no artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, pela pessoa responsável pela transferência de resíduos"⟩,
  ⟨2, "t", "A violação da proibição de exportação de resíduos destinados a eliminação prevista no n.º 1 do artigo 34.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "u", "A violação da proibição de exportação de resíduos destinados a valorização prevista no n.º 1 do artigo 36.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "v", "A violação da proibição de exportação de resíduos prevista no artigo 39.º ou no n.º 1 do artigo 40.º, ambos do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "w", "A violação da proibição de importação de resíduos destinados a eliminação nos termos do disposto no n.º 1 do artigo 41.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "x", "A violação da proibição de importação de resíduos destinados a valorização nos termos do disposto no n.º 1 do artigo 43.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "y", "O não cumprimento, pelo produtor ou pelo notificador ou por outras empresas envolvidas numa transferência e ou na valorização ou eliminação de resíduos, das obrigações de protecção do ambiente estabelecidas no artigo 49.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨2, "z", "A deposição de resíduos de construção e demolição em aterro em violação do disposto no n.º 1 do artigo 69.º"⟩,
]

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 (vigor 1900-01-01). Items aa) to ss). -/
def graveItemsAAtoSS : List Entry := [
  ⟨2, "aa", "A admissão de resíduos em aterro em violação do disposto nos n.os 2, 6 e 9 do artigo 69.º"⟩,
  ⟨2, "bb", "O não cumprimento da obrigação de notificação à entidade licenciadora, nos termos do disposto no n.º 7 do artigo 69.º"⟩,
  ⟨2, "cc", "A recusa de recepção de resíduos em violação do disposto no n.º 8 do artigo 69.º"⟩,
  ⟨2, "dd", "A inexistência do registo das quantidades e características dos resíduos depositados, nos termos do disposto no n.º 1 do artigo 71.º"⟩,
  ⟨2, "ee", "A não disponibilização da informação, pelo operador, nos termos do disposto no n.º 2 do artigo 71.º"⟩,
  ⟨2, "ff", "O não cumprimento das obrigações de acompanhamento e controlo do aterro previstas nas alíneas b) e e) do artigo 73.º"⟩,
  ⟨2, "gg", "A interrupção da exploração do aterro em violação do disposto no n.º 2 do artigo 74.º"⟩,
  ⟨2, "hh", "O encerramento do aterro em violação do disposto nas alíneas a) e b) do n.º 1 do artigo 75.º"⟩,
  ⟨2, "ii", "O incumprimento, pelo operador de gestão de resíduos, dos termos e condições constantes do respectivo título, previstos no n.º 4 do artigo 91.º"⟩,
  ⟨2, "jj", "O não cumprimento das condições impostas no alvará de licença previstas no n.º 5 do artigo 91.º"⟩,
  ⟨2, "kk", "O não cumprimento da obrigação de manutenção do contrato de seguro, nos termos do disposto no artigo 94.º"⟩,
  ⟨2, "ll", "A realização de operações de gestão de resíduos com base em licença transmitida sem observância do procedimento de transmissão de licença prevista no artigo 103.º"⟩,
  ⟨2, "mm", "A suspensão ou cessação voluntárias do exercício da actividade sem a obtenção da respectiva autorização prévia, nos termos do disposto no artigo 105.º"⟩,
  ⟨2, "nn", "O incumprimento da obrigação de inscrição no SRIR, pelas respectivas entidades sujeitas, de acordo com o artigo 161.º"⟩,
  ⟨2, "oo", "A violação dos deveres referidos no n.º 1 do artigo 215.º"⟩,
  ⟨2, "pp", "A violação do dever de sigilo constante do n.º 2 do artigo 215.º"⟩,
  ⟨2, "qq", "A violação do dever de sigilo constante do n.º 4 do artigo 218.º"⟩,
  ⟨2, "rr", "A violação dos deveres de informação constantes do n.º 1 do artigo 219.º"⟩,
  ⟨2, "ss", "A utilização do logótipo e da designação a que se refere o artigo 224.º, sem que a plataforma tenha sido objecto de autorização nos termos do artigo 221.º"⟩
]

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 (vigor 1900-01-01). Items of n.º 2 by letter, with the statute wording. -/
def graveItems : List Entry :=
  graveItemsAtoZ ++ graveItemsAAtoSS

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 3 (vigor 1900-01-01). Items of n.º 3 by letter, with the statute wording. -/
def muitoGraveItems : List Entry := [
  ⟨3, "a", "O abandono ou a descarga de resíduos em instalações ou locais não licenciados para a realização de operações de gestão de resíduos perigosos"⟩,
  ⟨3, "b", "A realização de operações de descarga ou incineração de resíduos no mar e de injecção de resíduos no solo, em violação do disposto no artigo 15.º"⟩,
  ⟨3, "c", "A realização sem título de operações de gestão de resíduos sujeitas aos regimes de licença ou concessão"⟩,
  ⟨3, "d", "A realização de operações de gestão de resíduos com base em licença suspensa ou revogada pela entidade licenciadora"⟩,
  ⟨3, "e", "A admissão em aterro de resíduos que não preencham os requisitos previstos nas alíneas a) ou b) do artigo 64.º"⟩,
  ⟨3, "f", "A deposição de resíduos não admissíveis em aterro em violação do disposto nas alíneas a), b), c) e d) do n.º 1 do artigo 65.º"⟩,
  ⟨3, "g", "A diluição ou a mistura de resíduos para efeitos de admissão em aterro, em violação do disposto no n.º 2 do artigo 65.º"⟩,
  ⟨3, "h", "A transferência de resíduos destinados a operações de eliminação ou de valorização identificadas na alínea b) do n.º 1 do artigo 3.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, sem notificação prévia à autoridade competente de expedição, nos termos do artigo 4.º do mesmo Regulamento"⟩,
  ⟨3, "i", "A transferência de resíduos destinados a operações de eliminação ou de valorização identificadas na alínea b) do n.º 1 do artigo 3.º do Regulamento, em violação da decisão das autoridades competentes de destino, de expedição e de trânsito, adoptada nos termos do artigo 9.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨3, "j", "A transferência de resíduos destinados a operações de eliminação ou de valorização identificadas na alínea b) do n.º 1 do artigo 3.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, em violação das condições impostas pelas autoridades competentes de destino, de expedição e de trânsito, nos termos do artigo 10.º do mesmo Regulamento"⟩,
  ⟨3, "k", "A transferência de resíduos destinados a operações de eliminação em violação da decisão de objecção à transferência, apresentada pela autoridade competente de destino ou de expedição, nos termos do disposto no artigo 11.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨3, "l", "A transferência de resíduos destinados a operações de valorização identificadas na alínea b) do n.º 1 do artigo 3.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, em violação da decisão de objecção à transferência apresentada pela autoridade competente de destino ou de expedição, nos termos do disposto no artigo 12.º do mesmo Regulamento"⟩,
  ⟨3, "m", "A transferência de resíduos destinados a operações de eliminação ou de valorização identificadas na alínea b) do n.º 1 do artigo 3.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho, sem notificação geral à autoridade competente de expedição, nos termos do disposto no n.º 1 do artigo 13.º do mesmo Regulamento, quando o notificador optar por esta modalidade de notificação"⟩,
  ⟨3, "n", "O não cumprimento da obrigação de retoma pelo notificador de facto, em caso de transferência ilegal nos termos do disposto na alínea a) do n.º 2 do artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨3, "o", "O não cumprimento da obrigação de retoma pelo notificador de direito, em caso de transferência ilegal nos termos do disposto na alínea b) do n.º 2 do artigo 24.º do Regulamento (CE) n.º 1013/2006, do Parlamento Europeu e do Conselho, de 14 de Junho"⟩,
  ⟨3, "p", "A violação da proibição de transferência de resíduos a partir de portos regionais para eliminação no mar territorial ou na zona económica exclusiva afecta aos Açores, nos termos do disposto no artigo 57.º"⟩,
  ⟨3, "q", "A deposição em aterros para resíduos inertes, em violação do disposto no n.º 1 do artigo 68.º"⟩,
  ⟨3, "r", "A deposição em aterros para resíduos perigosos, em violação do disposto no n.º 3 do artigo 68.º"⟩,
  ⟨3, "s", "A deposição em aterro de resíduos não abrangidos pelo alvará de licença sem autorização, em violação do disposto no artigo 70.º"⟩,
  ⟨3, "t", "O não cumprimento das obrigações de acompanhamento e controlo do aterro em violação das alíneas a), c) e d) e dos n.os 1 e 2 do artigo 73.º"⟩,
  ⟨3, "u", "O não cumprimento da decisão de encerramento do aterro emitida nos termos da alínea c) do n.º 1 do artigo 75.º"⟩,
  ⟨3, "v", "O não cumprimento das obrigações previstas nas alíneas a), c) e d) do n.º 3 e no n.º 6 do artigo 75.º"⟩,
  ⟨3, "w", "A violação das obrigações relativas à manutenção e controlo da célula de um aterro, nos termos do disposto no n.º 5 do artigo 75.º"⟩,
  ⟨3, "x", "A realização de uma operação de gestão de resíduos em violação do disposto no artigo 77.º"⟩,
  ⟨3, "y", "O início da execução do projecto sem a comunicação de aprovação do mesmo ou em violação das condições impostas ao operador, nos termos do disposto no artigo 89.º"⟩,
  ⟨3, "z", "A não adopção das medidas impostas pela entidade licenciadora nos termos do disposto no n.º 2 do artigo 101.º"⟩
]

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 4 (vigor 1900-01-01). Items of n.º 4 by letter, with the statute wording. -/
def subprodutosItems : List Entry := [
  ⟨4, "a", "A classificação e o encaminhamento de subprodutos animais e produtos transformados em violação do disposto nos artigos 8.º a 14.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "b", "A recolha, transporte e armazenagem de subprodutos animais e produtos transformados em violação do disposto no artigo 21.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "c", "A expedição de subprodutos animais e produtos transformados para outros Estados membros em violação do disposto no artigo 48.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "d", "A não manutenção dos registos das remessas previstos no artigo 22.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "e", "O desenvolvimento das actividades previstas nos artigos 23.º, 24.º, 27.º e 44.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro, sem a aprovação do departamento do governo regional competente em matéria de sanidade animal"⟩,
  ⟨4, "f", "A expedição para outros Estados membros de subprodutos animais ou de produtos deles derivados, em violação do disposto no artigo 6.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "g", "A colocação no mercado e exportação de proteínas animais transformadas e de outros produtos transformados que possam ser utilizados na alimentação animal em violação do disposto no artigo 31.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "h", "A colocação no mercado e exportação de alimentos para animais de companhia, ossos, couro e produtos técnicos em violação do disposto nos artigos 31.º, 32.º, 35.º e 36.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "i", "A utilização de subprodutos animais e produtos transformados para fins que sejam proibidos pelo artigo 11.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "j", "A utilização de subprodutos animais para os fins previstos nos artigos 17.º e 18.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro, sem autorização do departamento do governo regional competente em matéria de sanidade animal"⟩,
  ⟨4, "k", "A incineração ou enterramento in loco de subprodutos animais referidos no artigo 19.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro, sem autorização do departamento do governo regional competente em matéria de sanidade animal"⟩,
  ⟨4, "l", "O incumprimento das disposições relativas ao autocontrolo das unidades previstas nos artigos 28.º e 29.º do Regulamento (CE) n.º 1069/2009, do Parlamento Europeu e do Conselho, de 21 de Outubro"⟩,
  ⟨4, "m", "O exercício de actividades em unidades, entrepostos e estabelecimentos, sem a aprovação prevista no artigo 173.º"⟩,
  ⟨4, "n", "A falta de separação e de pesagem dos subprodutos animais e produtos transformados por categoria, assim como dos respectivos registos"⟩,
  ⟨4, "o", "A inexistência ou o incumprimento do plano de eliminação de subprodutos a que se refere o artigo 174.º"⟩,
  ⟨4, "p", "A inexistência ou o incumprimento do plano a que se refere o n.º 4 do artigo 177.º"⟩,
  ⟨4, "q", "O não pagamento da taxa pelos estabelecimentos de abate a que se refere o n.º 1 do artigo 178.º"⟩
]

/-- Classification of an offence. `outras` is art. 229 n.º 4 (no gravity label; fines in n.º 5). -/
inductive Class
  | leve | grave | muitoGrave | outras
  deriving DecidableEq, Repr

/-- The items listed in paragraph `n` of art. 229. -/
def itemsOf : Nat → List Entry
  | 1 => leveItems
  | 2 => graveItems
  | 3 => muitoGraveItems
  | 4 => subprodutosItems
  | _ => []

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1, 2, 3 e 4 (vigor 1900-01-01). Class of the item `letter` of paragraph `para`: leve (n.º 1), grave (n.º 2), muito grave (n.º 3), outras (n.º 4); `none` if there is no such item. -/
def classify (para : Nat) (letter : String) : Option Class :=
  if (itemsOf para).any (·.letter == letter) then
    match para with
    | 1 => some .leve
    | 2 => some .grave
    | 3 => some .muitoGrave
    | 4 => some .outras
    | _ => none
  else none

/-- The expected lettering of a list of `n` items: a, b, …, z, aa, bb, …, zz. -/
def letterSeq (n : Nat) : List String :=
  ((List.range 26).map (fun i => String.singleton (Char.ofNat (97 + i))) ++
   (List.range 26).map (fun i => String.singleton (Char.ofNat (97 + i)) ++ String.singleton (Char.ofNat (97 + i)))).take n

/-- The transcription has gapless lettering in every paragraph (no item lost or merged by the split). -/
theorem lettering_gapless :
    leveItems.map (·.letter) = letterSeq 40 ∧ graveItems.map (·.letter) = letterSeq 45 ∧
    muitoGraveItems.map (·.letter) = letterSeq 26 ∧ subprodutosItems.map (·.letter) = letterSeq 17 := by
  decide

/-- Item counts: 40 leves, 45 graves, 26 muito graves, 17 further infractions. -/
theorem item_counts :
    leveItems.length = 40 ∧ graveItems.length = 45 ∧ muitoGraveItems.length = 26 ∧ subprodutosItems.length = 17 := by
  decide

/-- Each paragraph's entries carry that paragraph's number. -/
theorem para_tags :
    (leveItems.all (·.para == 1)) = true ∧ (graveItems.all (·.para == 2)) = true ∧
    (muitoGraveItems.all (·.para == 3)) = true ∧ (subprodutosItems.all (·.para == 4)) = true := by
  decide

/-! ### N.º 5: fines for the n.º 4 offences -/

/-- Natural or legal person (pessoa singular / colectiva). -/
inductive Person
  | natural | legal
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 5 a), b), c) (vigor 1900-01-01). Fine frame (min, max) in cents for item `letter` of n.º 4: 250 to 3730 euros (natural), 2300 to 44 800 euros (legal), 2500 to 44 890 euros for q); `qSpecialis` selects whether c) replaces a)/b) for q). -/
def fineFrame (qSpecialis : Bool) (letter : String) (p : Person) : Option (Cents × Cents) :=
  if ¬ (subprodutosItems.any (·.letter == letter)) then none
  else if letter == "q" && qSpecialis then some (250000, 4489000)
  else match p with
    | .natural => some (25000, 373000)
    | .legal => some (230000, 4480000)

/-- Every frame has min ≤ max, under both readings. -/
theorem frame_ordered (qs : Bool) (l : String) (p : Person) (lo hi : Int)
    (h : fineFrame qs l p = some (lo, hi)) : lo ≤ hi := by
  unfold fineFrame at h
  split at h
  · cases h
  · split at h
    · cases h; decide
    · cases p <;> (cases h; decide)

/-- Item q) (taxa dos estabelecimentos de abate) falls under both a)/b) and c): the two readings give different frames
for both kinds of person. -/
theorem q_readings_differ (p : Person) : fineFrame true "q" p ≠ fineFrame false "q" p := by
  cases p <;> decide

/-- Under the special-rule reading, q) has a higher minimum and a higher maximum than the a)/b) frame for the same person. -/
theorem q_special_dominates_general (p : Person) :
    ∃ lo hi lo' hi', fineFrame true "q" p = some (lo, hi) ∧ fineFrame false "q" p = some (lo', hi') ∧
      lo' ≤ lo ∧ hi' ≤ hi ∧ (lo' < lo ∨ hi' < hi) := by
  cases p
  · exact ⟨250000, 4489000, 25000, 373000, by decide, by decide, by decide, by decide, Or.inl (by decide)⟩
  · exact ⟨250000, 4489000, 230000, 4480000, by decide, by decide, by decide, by decide, Or.inl (by decide)⟩

/-- Under the special-rule reading a natural person can be fined for q) up to 12 times the maximum for any other n.º 4
offence (44 890 euros against 3 730 euros). -/
theorem q_natural_person_gap :
    fineFrame true "q" .natural = some (250000, 4489000) ∧ fineFrame true "a" .natural = some (25000, 373000) ∧
      12 * 373000 < 4489000 := by
  decide

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 7 (vigor 1900-01-01). Maximum of a fine frame, in cents: raised to the calculable economic benefit when that exceeds the maximum and no other means can eliminate it, but by at most one third of the maximum. -/
def raisedMax (maxLimit benefit : Int) (otherMeansExist : Bool) : Int :=
  if maxLimit < benefit ∧ otherMeansExist = false then min benefit (maxLimit + maxLimit / 3) else maxLimit

/-- The raised maximum never falls below the legal maximum and never exceeds it by more than a third. -/
theorem raisedMax_bounds (m b : Int) (o : Bool) (hm : 0 ≤ m) :
    m ≤ raisedMax m b o ∧ raisedMax m b o ≤ m + m / 3 := by
  unfold raisedMax
  by_cases h : m < b ∧ o = false
  · rw [if_pos h]; omega
  · rw [if_neg h]; omega

/-- Without an economic benefit above the maximum, or if other means exist, the maximum stays. -/
theorem raisedMax_unchanged (m b : Int) (h : b ≤ m) : raisedMax m b false = m := by
  unfold raisedMax
  rw [if_neg]
  omega

/-! ## Art. 230: accessory sanctions -/

/-- The accessory sanctions of art. 230 n.º 3 a) to d). -/
inductive Sanction
  | seizure | professionBan | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 1 (vigor 1900-01-01). Together with the fine the authority may impose the adequate accessory sanctions when the gravity of the infraction justifies it. -/
def mayImposeAccessory (gravityJustifies sanctionAdequate : Bool) : Bool := gravityJustifies && sanctionAdequate

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 2 (vigor 1900-01-01). The authority may provisionally seize goods and documents whenever necessary. -/
def mayProvisionallySeize (necessary : Bool) : Bool := necessary

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 3 (vigor 1900-01-01). The four listed sanctions can be imposed with the fine only for breaches of Reg. (CE) 1069/2009 or of título III, and when gravity and guilt call for them. -/
def mayImposeListed (_s : Sanction) (breachOfReg1069OrTitleIII gravityAndGuiltJustify : Bool) : Bool :=
  breachOfReg1069OrTitleIII && gravityAndGuiltJustify

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 4 (vigor 1900-01-01). Sanctions b) to d) (not seizure) last at most two years from the final conviction. -/
def lastDay (s : Sanction) (finalDecision : Date) : Option Date :=
  match s with
  | .seizure => none
  | _ => some (addYears finalDecision 2)

/-- A sanction of kind b) to d) ending on `end_` respects n.º 4. Seizure has no time limit. -/
def durationOk (s : Sanction) (finalDecision end_ : Date) : Prop :=
  match lastDay s finalDecision with
  | none => True
  | some d => end_ ≤ d

instance (s : Sanction) (a b : Date) : Decidable (durationOk s a b) := by
  unfold durationOk; cases lastDay s a <;> infer_instance

/-- The limit is strictly later than the decision (for any valid-looking date). -/
theorem lastDay_after (s : Sanction) (t : Date) (d : Date) (h : s ≠ .seizure) (hd : lastDay s t = some d)
    (hv : t.d ≤ 28) : t < d := by
  cases s <;> simp [lastDay] at hd h
  all_goals
    subst hd
    show t.key < (addYears t 2).key
    simp only [Date.key, addYears]
    have : t.d ≤ Date.daysInMonth (t.y + 2) t.m := by
      unfold Date.daysInMonth
      split <;> (try split) <;> omega
    omega

/-! ## Art. 231: restoring the situation -/

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 1 (vigor 1900-01-01). The infringer is always bound to remove the causes and restore the previous situation. -/
def mustRestore (infringementCommitted : Bool) : Bool := infringementCommitted

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 2 (vigor 1900-01-01). If restoration is not voluntary the services act at the infringer's expense; the costs go to compulsory collection (execução fiscal) when not paid within 20 days of notification (`paidOnDay = none` means unpaid). -/
def compulsoryCollection (restorationVoluntary : Bool) (paidOnDay : Option Nat) : Bool :=
  !restorationVoluntary && (match paidOnDay with | none => true | some d => decide (20 < d))

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 3 (vigor 1900-01-01). Bond or financial guarantee given in the licensing is drawn first for the unpaid costs; the remainder is collected as in n.º 2. -/
def bondDrawn (unpaid bond : Int) : Int := max 0 (min bond unpaid)

/-- Remainder collected under n.º 2 after drawing the bond. -/
def remainderAfterBond (unpaid bond : Int) : Int := unpaid - bondDrawn unpaid bond

/-- Bond and remainder add up to the unpaid costs. -/
theorem bond_split (unpaid bond : Int) :
    bondDrawn unpaid bond + remainderAfterBond unpaid bond = unpaid := by
  unfold remainderAfterBond bondDrawn; omega

/-- A remainder exists exactly when the bond is insufficient (assuming a non-negative bond). -/
theorem remainder_pos_iff (unpaid bond : Int) (hb : 0 ≤ bond) :
    0 < remainderAfterBond unpaid bond ↔ bond < unpaid := by
  unfold remainderAfterBond bondDrawn; omega

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 4 (vigor 1900-01-01). Documents recording the expenses of n.º 2 are an executive title. -/
def isExecutiveTitle (documentsExpensesUnderN2 : Bool) : Bool := documentsExpensesUnderN2

/-! ## Art. 235: action plans -/

/-- Source: DLR 29/2011/A [decreto] art. 235 (vigor 2016-10-07). Deadline for the plans of art. 23:
one year from entry into force of the diploma, passed from a Sunday or holiday. -/
def planDeadline (entryInForce : Date) : Date := passaFim (addYears entryInForce 1)

/-- 30 December 2012 was a Sunday. -/
example : planDeadline (entryInForce publication) = ⟨2012, 12, 31⟩ := by
  decide +kernel

/-- Source: DLR 29/2011/A [decreto] art. 235 (vigor 2016-10-07). A waste-management entity (municipalities and municipal companies included) active at entry into force owes the plans; they are on time if produced by the deadline. -/
def planOnTime (activeAtEntry : Bool) (entry produced : Date) : Prop :=
  activeAtEntry = true → produced ≤ planDeadline entry

/-! ## Art. 237: transitional rules -/

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 1 (vigor 1900-01-01). A licence or concession issued up to and including the entry-into-force date stays in force on its original terms (subject to n.º 2). -/
def keepsOriginalTerms (issued entry : Date) : Prop := issued ≤ entry

instance (a b : Date) : Decidable (keepsOriginalTerms a b) := inferInstanceAs (Decidable (a ≤ b))

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 2 (vigor 1900-01-01). When changes are needed to adapt old titles, the licensing or concession authority must fix a calendarised deadline with measures. -/
def mustFixAdaptationSchedule (changesNeeded : Bool) : Bool := changesNeeded

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 3 (vigor 1900-01-01). For art. 182 n.º 4 the collection network must be operational in each municipality by 2012-06-30. -/
def networkOnTime (operational : Date) : Prop := operational ≤ ⟨2012, 6, 30⟩

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 4 (vigor 1900-01-01). Reusable packaging (art. 183) must be in place by the end of 2018 for islands with fewer than 5000 resident inhabitants; no deadline here for other islands. -/
def reusablePackagingDeadline (islandResidents : Nat) : Option Date :=
  if islandResidents < 5000 then some ⟨2018, 12, 31⟩ else none

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 4 (vigor 1900-01-01). Compliance with the reusable-packaging deadline on `on`. -/
def reusablePackagingOnTime (islandResidents : Nat) (compliedOn : Date) : Prop :=
  match reusablePackagingDeadline islandResidents with
  | none => True
  | some d => compliedOn ≤ d

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 5 (vigor 1900-01-01). Hospital-waste licences issued by the Direcção Regional de Saúde lapse six months after the entry into force. -/
def hospitalLicenceLapse (entry : Date) : Date := addMonths entry 6

/-- A hospital-waste licence (issued by the Direcção Regional de Saúde) has lapsed on `today`. -/
def hospitalLicenceLapsed (issuedByDRS : Bool) (entry today : Date) : Prop :=
  issuedByDRS = true ∧ hospitalLicenceLapse entry ≤ today

/-- Hospital licences lapse on 2012-06-30, a Saturday: a lapse does not move. -/
theorem hospital_lapse_example :
    hospitalLicenceLapse (entryInForce publication) = ⟨2012, 6, 30⟩ := by
  decide +kernel

/-! ## Art. 238: biodegradable municipal waste to landfill -/

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 (vigor 1900-01-01). Baseline year: 1995 if standardized Eurostat data exist for it, otherwise the latest earlier year with such data. -/
def baselineYear (hasEurostatData : Nat → Bool) : Option Nat :=
  if hasEurostatData 1995 then some 1995 else ((List.range 1995).reverse).find? hasEurostatData

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 a), b) (vigor 1900-01-01). Targets: landfilled biodegradable municipal waste at most 50 % of the baseline by 2013-07-31 and at most 35 % by 2020-07-31 (percentage, deadline). -/
def landfillTargets : List (Nat × Date) := [(50, ⟨2013, 7, 31⟩), (35, ⟨2020, 7, 31⟩)]

/-- The landfilled weight (tonnes) respects `pct` % of the baseline weight (tonnes). -/
def withinPct (landfilled baseline pct : Nat) : Prop := landfilled * 100 ≤ baseline * pct

instance (a b c : Nat) : Decidable (withinPct a b c) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 a), b) (vigor 1900-01-01). Target in force for a quantity measured on `date`: the 50 % target if measured up to 2013-07-31, the 35 % target if measured later and up to 2020-07-31; `none` after 2020-07-31 (no further target here). -/
def landfillCap (baseline : Nat) (date : Date) : Option Nat :=
  if date ≤ ⟨2013, 7, 31⟩ then some (baseline * 50 / 100)
  else if date ≤ ⟨2020, 7, 31⟩ then some (baseline * 35 / 100)
  else none

/-- The 35 % target is stricter than the 50 % one: meeting it implies meeting the first. -/
theorem target35_implies_50 (l b : Nat) (h : withinPct l b 35) : withinPct l b 50 := by
  unfold withinPct at *; omega

/-- The deadlines of the targets are strictly ordered. -/
theorem landfill_deadlines_ordered : (⟨2013, 7, 31⟩ : Date) < ⟨2020, 7, 31⟩ := by decide

/-! ## Art. 239: recycling and recovery targets -/

/-- `part` tonnes are at least `pct` % of `total` tonnes. -/
def atLeastPct (part total pct : Nat) : Prop := total * pct ≤ part * 100

instance (a b c : Nat) : Decidable (atLeastPct a b c) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 1 a) (vigor 1900-01-01). Preparation for reuse and recycling of municipal waste must reach at least 50 % by weight. -/
def municipalRecyclingTarget (reusedOrRecycled municipalTotal : Nat) : Prop := atLeastPct reusedOrRecycled municipalTotal 50

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 1 b) (vigor 1900-01-01). Non-hazardous construction and demolition waste (excluding natural materials of LER 17 05 04): preparation for reuse, recycling and other material recovery, including backfilling, at least 70 % by weight. -/
def cdwRecoveryTarget (materiallyRecovered cdwTotal : Nat) : Prop := atLeastPct materiallyRecovered cdwTotal 70

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 2 (vigor 1900-01-01). Both targets must be reached by 2020-12-31 (inclusive). -/
def targets239Met (reusedOrRecycled municipalTotal materiallyRecovered cdwTotal : Nat) (reachedOn : Date) : Prop :=
  reachedOn ≤ ⟨2020, 12, 31⟩ ∧ municipalRecyclingTarget reusedOrRecycled municipalTotal ∧
    cdwRecoveryTarget materiallyRecovered cdwTotal

/-- The 70 % target implies the 50 % share on the same quantities. -/
theorem seventy_implies_fifty (a b : Nat) (h : atLeastPct a b 70) : atLeastPct a b 50 := by
  unfold atLeastPct at *; omega

/-! ## Art. 241: abandoned vehicles -/

/-- Who collects an abandoned vehicle. -/
inductive Collector
  | municipal | regionalAdministration
  deriving DecidableEq, Repr

/-- Who sets the removal and collection fee (taxa) charged to the last known owner. -/
inductive FeeSetter
  | municipality | regionalMemberByPortaria
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 1 b), c) (vigor 1900-01-01). Fee set by the municipality when removal is by (or on behalf of) municipal services, by portaria of the regional member responsible for land transport when by regional services. -/
def feeSetter : Collector → FeeSetter
  | .municipal => .municipality
  | .regionalAdministration => .regionalMemberByPortaria

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 1 a) (vigor 1900-01-01). A vehicle collected and considered abandoned under the Código da Estrada is acquired by occupation by the municipality of the area where it was collected. -/
def acquiredByMunicipality (collectedAndAbandonedUnderCodigoEstrada : Bool) : Bool :=
  collectedAndAbandonedUnderCodigoEstrada

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 2 (vigor 1900-01-01). Rule a) also covers vehicles abandoned in favour of the Region that regional services did not remove from the place of collection within 30 days of collection (`removedOnDay = none`: never), if the place is municipal. -/
def acquiredByMunicipalityRegional (abandonedInFavourOfRegion : Bool) (removedOnDay : Option Nat)
    (placeIsMunicipal : Bool) : Bool :=
  abandonedInFavourOfRegion && placeIsMunicipal && (match removedOnDay with | none => true | some d => decide (30 < d))

/-- Who receives the fees and salvage proceeds. -/
inductive Recipient
  | fundoRegionalTransportesTerrestres | notFixedHere
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 3 (vigor 1900-01-01). Fees and sale of salvage and scrap from collection by regional services on roads and spaces managed by the Region are revenue of the Fundo Regional dos Transportes Terrestres, IPR. -/
def proceedsRecipient (byRegionalServices onRegionManagedSpace : Bool) : Recipient :=
  if byRegionalServices && onRegionManagedSpace then .fundoRegionalTransportesTerrestres else .notFixedHere

end Law.Acts.DLR_29_2011_A.P005
