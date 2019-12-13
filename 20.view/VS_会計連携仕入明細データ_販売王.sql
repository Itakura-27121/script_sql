--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携仕入明細_販売王]
--****** 更新履歴     : Rev 12.4.2   新規作成 田坂
--******              : Rev 12.4.4   消費税調整伝票は出力しないように修正 田坂
--******              : Rev 12.4.4   発注入数,支払予定日を追加 田坂
--******              : Rev 12.4.6   支払予定日はワークから取得するように変更 田坂
--******              : Rev 12.5.23  自社仕入先CDについて、ISNULL処理・NULLIF処理追加 吉村
--******              : Rev 12.5.23  数量項目、単価項目のマイナス制御を修正 吉村
--******              : Rev 15.7.17  事前実行ストアド廃止 鈴木
--******              : Rev 19.11.28 No.26 会計連携ダウンロードタイムアウトエラーの改善（s-1011） 松尾
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携仕入明細_販売王') and sysstat & 0xf = 2)
	drop view VS_会計連携仕入明細_販売王
GO

CREATE VIEW VS_会計連携仕入明細_販売王

AS

SELECT W_一時保存_伝票データ.作成日時
     , W_一時保存_伝票データ.SESSIONID
     , W_一時保存_伝票データ.サーバー名
     , W_一時保存_伝票データ.企業CD
     , M_企業.企業名称
     , M_店舗.FCｵｰﾅｰ企業CD AS FC企業CD
     , W_一時保存_伝票データ.店舗CD
     , M_店舗.店舗名称
     , M_店舗.地区CD
     , M_地区.地区名称
     , M_店舗.業態CD
     , M_業態.業態名称
     , W_一時保存_伝票データ.部門CD
     , ISNULL(M_部門.部門名称, '') AS 部門名称
     , W_一時保存_伝票データ.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL( NULLIF(M_企業仕入先.自社仕入先CD, ''), W_一時保存_伝票データ.仕入先CD) AS 自社仕入先CD
     , M_企業仕入先.消費税区分
     , M_企業仕入先.消費税計算区分
     , W_一時保存_伝票データ.仕入先営業所CD
     , ISNULL(M_仕入先営業所.営業所名称, '') AS 営業所名称
     , W_一時保存_伝票データ.科目CD
     , M_科目.科目名称
     , W_一時保存_伝票データ.発注日
     , W_一時保存_伝票データ.仕入日
     , W_一時保存_伝票データ.精算仕入日
     , CASE W_一時保存_伝票データ.伝票区分 
       WHEN 0 THEN 1 
       WHEN 1 THEN 2 
       END AS 伝票区分
     , CASE W_一時保存_伝票データ.支払区分 
       WHEN 0 THEN 2 
       ELSE W_一時保存_伝票データ.支払区分 
       END AS 支払区分
     , W_一時保存_伝票データ.備考
     , W_一時保存_伝票データ.企業伝票番号
     , W_一時保存_伝票データ.行番号
     , W_一時保存_伝票データ.企業食材CD
     , ISNULL(M_企業食材.企業食材名称, '') AS 企業食材名称
     , W_一時保存_伝票データ.業者食材CD
     , CASE 
       WHEN W_一時保存_伝票データ.伝票区分 <> 1 
       THEN W_一時保存_伝票データ.仕入数量 
       ELSE W_一時保存_伝票データ.仕入数量 * - 1 
       END AS 仕入数量
     , W_一時保存_伝票データ.仕入単価
     , CASE 
       WHEN W_一時保存_伝票データ.伝票区分 <> 1 
       THEN W_一時保存_伝票データ.仕入金額 
       ELSE W_一時保存_伝票データ.仕入金額 * - 1 
       END AS 仕入金額
     , W_一時保存_伝票データ.店舗仕入単価
     , CASE 
       WHEN W_一時保存_伝票データ.伝票区分 <> 1 
       THEN W_一時保存_伝票データ.店舗仕入金額 
       ELSE W_一時保存_伝票データ.店舗仕入金額 * - 1 
       END AS 店舗仕入金額
     , dbo.fn_ReflectShiharaiKubun( 
       CASE 
         WHEN M_企業仕入先.支払日 = 99 
         THEN CONVERT( 
           CHAR
           , DATEADD( 
             DAY
             , - 1
             , DATENAME(YEAR, DATEADD(MONTH, + 1, TMP_仕入日.計算仕入日)) + '/' + DATENAME(MONTH, DATEADD(MONTH, + 1, TMP_仕入日.計算仕入日))
              + '/' + '01'
           ) 
           , 111
         ) 
         ELSE TMP_仕入日.計算仕入日 
         END
       , M_企業仕入先.支払区分
     ) AS 支払予定日
     , ISNULL(M_業者企業食材.発注入数, '') AS 発注入数 
FROM
  W_一時保存_伝票データ 
  INNER JOIN M_企業仕入先 
    ON W_一時保存_伝票データ.企業CD = M_企業仕入先.企業CD 
    AND W_一時保存_伝票データ.仕入先CD = M_企業仕入先.仕入先CD 
  INNER JOIN ( 
    SELECT
      TMP_仕入伝票HF.作成日時
      , TMP_仕入伝票HF.SESSIONID
      , TMP_仕入伝票HF.サーバー名
      , TMP_仕入伝票HF.企業CD
      , TMP_仕入伝票HF.企業伝票番号
      , TMP_仕入伝票HF.行番号
      , 
      LEFT ( 
        CONVERT( 
          CHAR
          , DATEADD( 
            MONTH
            , TMP_企業仕入先.支払ｻｲﾄ + CASE 
              WHEN 
              RIGHT (TMP_仕入伝票HF.精算仕入日, 2) <= TMP_企業仕入先.締日 
              THEN 0 
              ELSE 1 
              END
            , TMP_仕入伝票HF.精算仕入日
          ) 
          , 111
        ) 
        , 8
      ) + CASE 
        WHEN TMP_企業仕入先.支払日 = 99 
        THEN '01' 
        ELSE STR(TMP_企業仕入先.支払日, 2) 
        END AS 計算仕入日 
    FROM
      W_一時保存_伝票データ AS TMP_仕入伝票HF 
      INNER JOIN M_企業仕入先 AS TMP_企業仕入先 
        ON TMP_仕入伝票HF.企業CD = TMP_企業仕入先.企業CD 
        AND TMP_仕入伝票HF.仕入先CD = TMP_企業仕入先.仕入先CD
  ) AS TMP_仕入日 
    ON W_一時保存_伝票データ.作成日時 = TMP_仕入日.作成日時 
    AND W_一時保存_伝票データ.SESSIONID = TMP_仕入日.SESSIONID 
    AND W_一時保存_伝票データ.サーバー名 = TMP_仕入日.サーバー名 
    AND W_一時保存_伝票データ.企業CD = TMP_仕入日.企業CD 
    AND W_一時保存_伝票データ.企業伝票番号 = TMP_仕入日.企業伝票番号 
    AND W_一時保存_伝票データ.行番号 = TMP_仕入日.行番号 
  LEFT OUTER JOIN M_企業 
    ON W_一時保存_伝票データ.企業CD = M_企業.企業CD 
  LEFT OUTER JOIN M_店舗 
    ON W_一時保存_伝票データ.企業CD = M_店舗.企業CD 
    AND W_一時保存_伝票データ.店舗CD = M_店舗.店舗CD 
  LEFT OUTER JOIN M_部門 
    ON W_一時保存_伝票データ.企業CD = M_部門.企業CD 
    AND W_一時保存_伝票データ.店舗CD = M_部門.店舗CD 
    AND W_一時保存_伝票データ.部門CD = M_部門.部門CD 
  LEFT OUTER JOIN M_地区 
    ON M_店舗.企業CD = M_地区.企業CD 
    AND M_店舗.地区CD = M_地区.地区CD 
  LEFT OUTER JOIN M_業態 
    ON M_店舗.企業CD = M_業態.企業CD 
    AND M_店舗.業態CD = M_業態.業態CD 
  LEFT OUTER JOIN M_仕入先営業所 
    ON W_一時保存_伝票データ.仕入先CD = M_仕入先営業所.仕入先CD 
    AND W_一時保存_伝票データ.仕入先営業所CD = M_仕入先営業所.営業所CD 
  LEFT OUTER JOIN M_科目 
    ON W_一時保存_伝票データ.企業CD = M_科目.企業CD 
    AND W_一時保存_伝票データ.科目CD = M_科目.科目CD 
  LEFT OUTER JOIN M_企業食材 
    ON W_一時保存_伝票データ.企業CD = M_企業食材.企業CD 
    AND W_一時保存_伝票データ.企業食材CD = M_企業食材.企業食材CD 
  LEFT OUTER JOIN M_業者企業食材 
    ON ( 
      CASE 
        WHEN M_企業食材.新仕入先開始日 >= W_一時保存_伝票データ.精算仕入日 
        THEN M_企業食材.旧食材ID 
        ELSE M_企業食材.新食材ID 
        END
    ) = M_業者企業食材.食材ID 
WHERE
  (W_一時保存_伝票データ.伝票区分 IN (0, 1))

GO

