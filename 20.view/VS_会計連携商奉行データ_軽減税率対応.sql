--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_会計連携商奉行データ_軽減税率対応]
--****** 更新履歴     : Rev 19.9.3   新規作成 No.18_015 軽減税率対応(s-57) by 岩武
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携商奉行データ_軽減税率対応') and sysstat & 0xf = 2)
	drop view VS_会計連携商奉行データ_軽減税率対応
GO

CREATE VIEW VS_会計連携商奉行データ_軽減税率対応

AS

SELECT 実績データ.企業CD
     , 実績データ.企業名称
     , 実績データ.FC企業CD
     , 実績データ.店舗CD
     , 実績データ.店舗CD文字列
     , 実績データ.店舗名称
     , 実績データ.地区CD
     , 実績データ.地区名称
     , 実績データ.業態CD
     , 実績データ.業態名称
     , 実績データ.部門CD
     , 実績データ.部門名称
     , 実績データ.仕入先CD
     , 実績データ.仕入先略称
     , 実績データ.自社仕入先CD
     , 実績データ.消費税区分
     , 実績データ.消費税計算区分
     , 実績データ.仕入先営業所CD
     , 実績データ.営業所名称
     , 実績データ.科目CD
     , 実績データ.科目名称
     , 実績データ.発注日
     , 実績データ.仕入日
     , 実績データ.精算仕入日
     , 実績データ.伝票区分
     , 実績データ.支払区分
     , 実績データ.備考
     , 実績データ.企業伝票番号
     , 実績データ.行番号
     , 実績データ.企業食材CD
     , 実績データ.企業食材名称
     , 実績データ.業者食材CD
     , 実績データ.仕入数量
     , 実績データ.仕入単価
     , 実績データ.仕入金額
     , 実績データ.店舗仕入単価
     , 実績データ.店舗仕入金額
     , 実績データ.入数
     , 実績データ.発注単位
     , 実績データ.摘要名称
     , 実績データ.摘要文言
     , 実績データ.商奉行_税込区分
     , 実績データ.商奉行_伝票区分
     , 実績データ.商奉行_売上区分
     , 実績データ.伝票外税消費税金額
     , 実績データ.店舗伝票外税消費税金額
     , 実績データ.商奉行_課税区分
     , 実績データ.商奉行_税率種別
     , 実績データ.商奉行_税率
     , 実績データ.店舗伝票外税消費税金額 + 実績データ.店舗伝票内税消費税金額 AS 店舗伝票消費税金額
FROM
(SELECT S_仕入伝票HF.企業CD
     , M_企業.企業名称
     , M_店舗.FCｵｰﾅｰ企業CD FC企業CD
     , S_仕入伝票HF.店舗CD
     , RIGHT('0000' + S_仕入伝票HF.店舗CD, 4) AS 店舗CD文字列
     , M_店舗.店舗名称
     , M_店舗.地区CD
     , M_地区.地区名称
     , M_店舗.業態CD
     , M_業態.業態名称
     , S_仕入伝票HF.部門CD
     , IsNull(M_部門.部門名称, '') AS 部門名称
     , S_仕入伝票HF.仕入先CD
     , M_企業仕入先.仕入先略称
     , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), S_仕入伝票HF.仕入先CD) AS 自社仕入先CD
     , M_企業仕入先.消費税区分
     , M_企業仕入先.消費税計算区分
     , S_仕入伝票HF.仕入先営業所CD
     , IsNull(M_仕入先営業所.営業所名称, '') AS 営業所名称
     , S_仕入伝票HF.科目CD
     , M_科目.科目名称
     , S_仕入伝票HF.発注日
     , S_仕入伝票HF.仕入日
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
     , S_仕入伝票HF.備考
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票MF.行番号
     , S_仕入伝票MF.企業食材CD
     , IsNull(M_企業食材.企業食材名称, '') AS 企業食材名称
     , S_仕入伝票MF.業者食材CD
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.仕入数量
            ELSE S_仕入伝票MF.仕入数量 * -1
        END AS 仕入数量
     , S_仕入伝票MF.仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.仕入金額
            ELSE S_仕入伝票MF.仕入金額 * -1
        END AS 仕入金額
     , S_仕入伝票MF.店舗仕入単価
     , CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票MF.店舗仕入金額
            ELSE S_仕入伝票MF.店舗仕入金額 * -1
        END AS 店舗仕入金額
     , (CASE WHEN S_仕入伝票HF.精算仕入日 >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新発注入数 ELSE VM_企業店舗食材.発注入数 END) AS 入数
     , ISNULL(M_発注単位.単位名称,'') AS 発注単位
     , ISNULL(M_摘要名称.摘要名称,'') AS 摘要名称
     , ISNULL(S_仕入伝票MF.摘要文言,'') AS 摘要文言
	 , CASE WHEN S_仕入伝票MF.消費税区分 = 1 THEN 2 ELSE 1 END AS 商奉行_税込区分
     , CASE S_仕入伝票HF.支払区分 WHEN 1 THEN 1 ELSE 0 END AS 商奉行_伝票区分
     , CASE S_仕入伝票HF.伝票区分 WHEN 1 THEN 1 WHEN 2 THEN 7 ELSE 0 END AS 商奉行_売上区分
     , CASE WHEN S_仕入伝票MF.行番号 = (SELECT MIN(行番号) FROM S_仕入伝票MF M WHERE M.企業CD=S_仕入伝票HF.企業CD AND M.企業伝票番号=S_仕入伝票HF.企業伝票番号) THEN
	        CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票HF.伝票外税消費税金額 
			ELSE S_仕入伝票HF.伝票外税消費税金額 * -1 END 
	   ELSE 0 END AS 伝票外税消費税金額
     , CASE WHEN S_仕入伝票MF.行番号 = (SELECT MIN(行番号) FROM S_仕入伝票MF M WHERE M.企業CD=S_仕入伝票HF.企業CD AND M.企業伝票番号=S_仕入伝票HF.企業伝票番号) THEN
	        CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票HF.店舗伝票外税消費税金額 
			ELSE S_仕入伝票HF.店舗伝票外税消費税金額 * -1 END 	 
	   ELSE 0 END AS 店舗伝票外税消費税金額
	 , CASE WHEN S_仕入伝票MF.消費税区分 = 2 THEN 2 ELSE 1 END AS 商奉行_課税区分
	 , CASE WHEN S_仕入伝票MF.消費税率区分 = 0 THEN 1 ELSE 0 END AS 商奉行_税率種別
	 , CASE WHEN S_仕入伝票MF.消費税区分 = 2 THEN 0 ELSE CASE WHEN S_仕入伝票MF.消費税率区分 = 0 THEN S_仕入伝票ｻﾌﾞHF.消費税率_軽減 ELSE S_仕入伝票ｻﾌﾞHF.消費税率 END END AS 商奉行_税率
	 , CASE WHEN S_仕入伝票MF.行番号 = (SELECT MIN(行番号) FROM S_仕入伝票MF M WHERE M.企業CD=S_仕入伝票HF.企業CD AND M.企業伝票番号=S_仕入伝票HF.企業伝票番号) THEN
	        CASE WHEN S_仕入伝票HF.伝票区分 <> 1
            THEN S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額 
			ELSE S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額 * -1 END 	 
	   ELSE 0 END AS 店舗伝票内税消費税金額
  FROM S_仕入伝票HF
  LEFT JOIN
       S_仕入伝票ｻﾌﾞHF
    ON S_仕入伝票HF.企業CD = S_仕入伝票ｻﾌﾞHF.企業CD
   AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票ｻﾌﾞHF.企業伝票番号
  LEFT JOIN
       S_仕入伝票MF
    ON S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
   AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号
  LEFT JOIN
       M_企業
    ON S_仕入伝票HF.企業CD = M_企業.企業CD
  LEFT JOIN
       M_店舗
    ON S_仕入伝票HF.企業CD = M_店舗.企業CD
   AND S_仕入伝票HF.店舗CD = M_店舗.店舗CD
  LEFT JOIN
       M_部門
    ON S_仕入伝票HF.企業CD = M_部門.企業CD
   AND S_仕入伝票HF.店舗CD = M_部門.店舗CD
   AND S_仕入伝票HF.部門CD = M_部門.部門CD
  LEFT JOIN
       M_地区
    ON M_店舗.企業CD = M_地区.企業CD
   AND M_店舗.地区CD = M_地区.地区CD
  LEFT JOIN
       M_業態
    ON M_店舗.企業CD = M_業態.企業CD
   AND M_店舗.業態CD = M_業態.業態CD
  LEFT JOIN
       M_企業仕入先
    ON S_仕入伝票HF.企業CD = M_企業仕入先.企業CD
   AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD
  LEFT JOIN
       M_仕入先営業所
    ON S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD
   AND S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD
  LEFT JOIN
       M_科目
    ON S_仕入伝票HF.企業CD = M_科目.企業CD
   AND S_仕入伝票HF.科目CD = M_科目.科目CD
  LEFT JOIN
       M_企業食材
    ON S_仕入伝票MF.企業CD = M_企業食材.企業CD
   AND S_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD
  LEFT JOIN
       VM_企業店舗食材
    ON VM_企業店舗食材.企業CD = S_仕入伝票HF.企業CD
   AND VM_企業店舗食材.店舗CD = S_仕入伝票HF.店舗CD
   AND VM_企業店舗食材.企業食材CD = S_仕入伝票MF.企業食材CD
  LEFT JOIN
       M_単位 AS M_発注単位
    ON M_発注単位.単位CD = (CASE WHEN S_仕入伝票HF.精算仕入日 >= VM_企業店舗食材.新仕入先開始日 THEN VM_企業店舗食材.新発注単位 ELSE VM_企業店舗食材.発注単位 END)
  LEFT JOIN
       M_摘要名称
    ON M_摘要名称.企業CD = S_仕入伝票HF.企業CD
   AND M_摘要名称.仕入先CD = S_仕入伝票HF.仕入先CD
   AND M_摘要名称.摘要CD = S_仕入伝票MF.摘要CD
  WHERE S_仕入伝票HF.伝票区分 <> 2
) AS 実績データ

LEFT JOIN
     M_企業仕入先 WITH(NOLOCK)
  ON 実績データ.企業CD = M_企業仕入先.企業CD
 AND 実績データ.仕入先CD = M_企業仕入先.仕入先CD
LEFT JOIN
     M_ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
  ON ID=1

WHERE 実績データ.精算仕入日 >= LEFT(DBO.FN_GETGETSUDOHANNI2(LEFT(M_ｺﾝﾄﾛｰﾙ.軽減税率開始日, 7), M_企業仕入先.締日, 1), 10)

GO

