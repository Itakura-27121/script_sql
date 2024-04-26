--*************************************************************
--****** オブジェクト : ビュー [toho].[VK_会計連携FC支払データ]
--****** 更新履歴 　　: Rev 11.11.10 新規作成 鈴木
--****** 更新履歴     : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--****** 更新履歴     : Rev 24.4.26  V2A9-981 会計連携ダウンロード 承認済み請求データの抽出（s-1287） 山下
--*************************************************************
if exists (select * from sysobjects where id = object_id('VK_会計連携FC支払データ') and sysstat & 0xf = 2)
	drop view VK_会計連携FC支払データ
GO

CREATE VIEW VK_会計連携FC支払データ

AS

SELECT K_FC支払伝票HF.企業CD
     , K_FC支払伝票HF.伝票番号
     , K_FC支払伝票HF.FC親企業CD FC企業CD
     , K_FC支払伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), K_FC支払伝票HF.仕入先CD) AS 自社仕入先CD
     , K_FC支払伝票HF.支払日
     , K_FC支払伝票MF.行番号
     , K_FC支払伝票MF.支払方法
     , K_FC支払伝票MF.支払金額
	 , CASE
           -- 新事業者区分
           WHEN S_仕入伝票HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_新事業者区分開始日 THEN
                 CASE
                      -- 課税事業者の場合
                      WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 1 THEN
                           CASE
                                WHEN S_仕入伝票HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日 THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号
                                ELSE ''
                           END
                      -- 免税事業者の場合
                      WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 2 THEN ''
                      -- 未設定の場合
                      WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 0 THEN
                           CASE
                                -- 新事業者区分
                                WHEN  S_仕入伝票HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN
                                     CASE
                                          -- 課税事業者の場合
                                          WHEN M_仕入先.新事業者区分 = 1 AND S_仕入伝票HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号
                                          ELSE ''
                                     END
                                -- 事業者区分
                                ELSE
                                     CASE
                                          -- 課税事業者の場合
                                          WHEN M_仕入先.事業者区分 = 1 AND S_仕入伝票HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号
                                          ELSE ''
                                     END
                           END
                 END
            -- 事業者区分
            ELSE
                 CASE 
                      -- 課税事業者の場合
                      WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 1 THEN 
                           CASE 
                                WHEN S_仕入伝票HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日 THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号
                                ELSE ''
                           END
                      -- 免税事業者の場合
                      WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 2 THEN ''
                      -- 未設定の場合
                      WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 0 THEN 
                           CASE 
                                -- 新事業者区分    
                                WHEN S_仕入伝票HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN 
                                     CASE
                                          -- 課税事業者の場合
                                          WHEN M_仕入先.新事業者区分 = 1 AND S_仕入伝票HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号
                                          ELSE ''
                                     END
                                -- 事業者区分    
                                ELSE 
                                     CASE
                                          -- 課税事業者の場合
                                          WHEN M_仕入先.事業者区分 = 1 AND S_仕入伝票HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号
                                          ELSE ''
                                     END
                           END
                 END
       END AS 適格請求書発行事業者登録番号
     , CASE
            -- 新事業者区分
            WHEN S_仕入伝票HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_新事業者区分開始日 THEN 
                 CASE
                      -- 未設定の場合
                      WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 0 THEN 
                           CASE
                                -- 新事業者区分
                                WHEN S_仕入伝票HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN M_仕入先.新事業者区分
                                -- 事業者区分
                                ELSE M_仕入先.事業者区分
                           END
                      ELSE M_企業仕入先.企業発行適格請求書_新事業者区分
                 END
            -- 事業者区分
            ELSE
                 CASE
                      WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 0 THEN
                           CASE
                                -- 新事業者区分
                                WHEN S_仕入伝票HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN M_仕入先.新事業者区分
                                -- 事業者区分
                                ELSE M_仕入先.事業者区分
                           END
                      ELSE M_企業仕入先.企業発行適格請求書_事業者区分
                 END
       END AS 事業者区分
  FROM K_FC支払伝票HF
  LEFT JOIN
       K_FC支払伝票MF
    ON K_FC支払伝票HF.企業CD = K_FC支払伝票MF.企業CD
   AND K_FC支払伝票HF.伝票番号 = K_FC支払伝票MF.伝票番号
   AND K_FC支払伝票HF.FC親企業CD = K_FC支払伝票MF.FC親企業CD
  LEFT JOIN
       M_企業仕入先
    ON K_FC支払伝票HF.FC親企業CD = M_企業仕入先.企業CD
   AND K_FC支払伝票HF.仕入先CD = M_企業仕入先.仕入先CD
  LEFT JOIN S_仕入伝票HF
    ON K_FC支払伝票HF.企業CD = S_仕入伝票HF.企業CD
   AND K_FC支払伝票HF.伝票番号 = S_仕入伝票HF.企業伝票番号
  LEFT JOIN 
       M_仕入先 WITH(NOLOCK)
    ON K_FC支払伝票HF.仕入先CD = M_仕入先.仕入先CD 

GO

