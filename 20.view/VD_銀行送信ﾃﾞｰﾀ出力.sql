--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_銀行送信ﾃﾞｰﾀ出力]
--****** 更新履歴     : 2007/03/20 新規作成 iiduka.
--****** 更新履歴     : 2007/04/20 口座情報を請求マスタより取得するように変更 Yamamura.
--****** 更新履歴     : 2010/07/23 引落預金種別の区分をコンバート 
--									ｱｽﾋﾟｯﾄ 0:普通,1:当座 → りそな 1:普通,2:当座  Yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_銀行送信ﾃﾞｰﾀ出力') and sysstat & 0xf = 2)
	drop view VD_銀行送信ﾃﾞｰﾀ出力
GO

CREATE VIEW VD_銀行送信ﾃﾞｰﾀ出力

AS

SELECT 
  引落日
 ,引落銀行番号
 ,引落支店番号
 ,引落預金種類
 ,引落口座番号
 ,請求金額
 ,口座名義
 ,顧客番号
 ,ホストCD
 ,請求年月

FROM
	(SELECT 
		 CONVERT(varchar,DATEPART(m, D_請求書履歴.入金予定日)) + CONVERT(varchar,DATEPART(d, D_請求書履歴.入金予定日)) 引落日
		,IsNull(D_請求個別.引落銀行CD,IsNull(D_請求.引落銀行CD,WK_企業マスタ.取引銀行CD))				引落銀行番号
		,IsNull(D_請求個別.引落銀行支店CD,IsNull(D_請求.引落銀行支店CD,WK_企業マスタ.取引銀行支店CD))	引落支店番号
		,IsNull(D_請求個別.預金種別,IsNull(D_請求.預金種別,WK_企業マスタ.預金種別))+1					引落預金種類
		,IsNull(D_請求個別.口座番号,IsNull(D_請求.口座番号,WK_企業マスタ.口座番号))						引落口座番号
		,WK_累計請求金額.累計請求金額 - IsNull(WK_入金金額.入金,0) 請求金額
		,IsNull(D_請求個別.口座名義,IsNull(D_請求.口座名義,WK_企業マスタ.口座名))						口座名義
		,'18719000'  + RIGHT('0000' + CONVERT(varchar,D_請求書履歴.店舗CD),4) + RIGHT('00000000' + CONVERT(varchar,D_請求書履歴.企業CD),8)	顧客番号
		,ISNULL(D_請求個別.得意先CD,D_請求.得意先CD)	ホストCD
		,LEFT(D_請求書履歴.利用期間自,7)				請求年月
		,ISNULL(D_請求個別.自動引落区分,D_請求.自動引落区分)	自動引落区分
	FROM D_請求書履歴

	LEFT JOIN D_請求
	  ON D_請求書履歴.企業CD=D_請求.企業CD
	 AND D_請求書履歴.企業区分=D_請求.企業区分

	LEFT JOIN D_請求個別
	  ON D_請求書履歴.企業CD=D_請求個別.企業CD 
	 AND D_請求書履歴.店舗CD=D_請求個別.店舗CD 
	 AND D_請求書履歴.企業区分=D_請求個別.企業区分

	LEFT JOIN (
		SELECT 3 企業区分,企業CD,企業名称 名称,取引銀行CD,取引銀行支店CD,預金種別,口座番号,口座名 FROM M_企業
		UNION
		SELECT 2 企業区分,仕入先CD 企業CD,仕入先名称 名称,取引銀行CD,取引銀行支店CD,預金種別,口座番号,口座名 FROM M_仕入先) WK_企業マスタ
	  ON D_請求書履歴.企業区分=WK_企業マスタ.企業区分
	 AND D_請求書履歴.企業CD=WK_企業マスタ.企業CD

	LEFT JOIN (
		SELECT 3 企業区分,企業CD,店舗CD,店舗名称 FROM M_店舗
		UNION
		SELECT 2 企業区分,仕入先CD 企業CD,営業所CD 店舗CD,営業所名称 店舗名称 FROM M_仕入先営業所) WK_店舗マスタ
	  ON D_請求書履歴.企業区分=WK_店舗マスタ.企業区分
	 AND D_請求書履歴.企業CD=WK_店舗マスタ.企業CD
	 AND D_請求書履歴.店舗CD=WK_店舗マスタ.店舗CD

	LEFT JOIN (
		SELECT D_請求書履歴.企業区分,D_請求書履歴.企業CD,D_請求書履歴.店舗CD,LEFT(IsNull(D_請求書履歴.利用期間自,''),7) 対象締年月,SUM(WK_入金.入金) 入金 
		FROM D_請求書履歴
		LEFT JOIN (
			SELECT 企業区分,企業CD,店舗CD,対象締年月,SUM(入金金額+振込手数料金額) 入金 FROM D_入金
			GROUP BY 企業区分,企業CD,店舗CD,対象締年月) WK_入金
		  ON D_請求書履歴.企業区分=WK_入金.企業区分
		 and D_請求書履歴.企業CD=WK_入金.企業CD
		 and D_請求書履歴.店舗CD=WK_入金.店舗CD
		WHERE D_請求書履歴.企業区分=WK_入金.企業区分
		  and D_請求書履歴.企業CD=WK_入金.企業CD
		  and D_請求書履歴.店舗CD=WK_入金.店舗CD
		  and left(IsNull(D_請求書履歴.利用期間自,''),7)>=WK_入金.対象締年月
		GROUP BY D_請求書履歴.企業区分,D_請求書履歴.企業CD,D_請求書履歴.店舗CD,left(IsNull(D_請求書履歴.利用期間自,''),7)
		) WK_入金金額
	  ON D_請求書履歴.企業区分=WK_入金金額.企業区分
	 AND D_請求書履歴.企業CD=WK_入金金額.企業CD
	 AND D_請求書履歴.店舗CD=WK_入金金額.店舗CD
	 AND LEFT(D_請求書履歴.利用期間自,7) = WK_入金金額.対象締年月
	 
	LEFT JOIN (
		SELECT D_請求書履歴.企業区分,D_請求書履歴.企業CD,D_請求書履歴.店舗CD,LEFT(IsNull(D_請求書履歴.利用期間自,''),7) 対象締年月,SUM(WK_累計請求.累計請求金額) 累計請求金額
		FROM D_請求書履歴
		LEFT JOIN (SELECT 企業区分,企業CD,店舗CD,left(IsNull(利用期間自,''),7) 対象締年月
				   ,SUM(当月請求金額+当月消費税+前月課金差額+前月課金税差額) 累計請求金額 
				   FROM D_請求書履歴
		 		   GROUP BY 企業区分,企業CD,店舗CD,left(IsNull(利用期間自,''),7)) WK_累計請求
		  ON D_請求書履歴.企業区分=WK_累計請求.企業区分
		 and D_請求書履歴.企業CD=WK_累計請求.企業CD
		 and D_請求書履歴.店舗CD=WK_累計請求.店舗CD
		WHERE D_請求書履歴.企業区分=WK_累計請求.企業区分
		 and D_請求書履歴.企業CD=WK_累計請求.企業CD
		 and D_請求書履歴.店舗CD=WK_累計請求.店舗CD
		 and left(IsNull(D_請求書履歴.利用期間自,''),7)>=WK_累計請求.対象締年月
		GROUP BY D_請求書履歴.企業区分,D_請求書履歴.企業CD,D_請求書履歴.店舗CD,left(IsNull(D_請求書履歴.利用期間自,''),7)
		) WK_累計請求金額
	  ON D_請求書履歴.企業区分=WK_累計請求金額.企業区分
	 AND D_請求書履歴.企業CD=WK_累計請求金額.企業CD
	 AND D_請求書履歴.店舗CD=WK_累計請求金額.店舗CD
	 AND LEFT(D_請求書履歴.利用期間自,7) = WK_累計請求金額.対象締年月
	) WK_請求書履歴

WHERE 請求金額 <> 0
AND 自動引落区分 = 1

GO
