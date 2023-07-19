--*************************************************************
--****** オブジェクト : View [VM_FDBﾒｰｶｰ登録商品]
--****** 更新履歴 　　: 2010/02/22 新規作成 By 山村
--******          　　: 2014/08/28 「企業公開商品ﾌﾗｸﾞ」追加 By 西野
--******          　　: Rev 23.6.13  V2A9-98 食の安心情報サービス　リニューアル（s-1162） by 松尾
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_FDBﾒｰｶｰ登録商品') and sysstat & 0xf = 2)
	drop view VM_FDBﾒｰｶｰ登録商品
GO

CREATE VIEW VM_FDBﾒｰｶｰ登録商品

AS

SELECT
	M_FDBﾒｰｶｰ登録商品_IN.ASPITﾒｰｶｰCD,
	M_FDBﾒｰｶｰ登録商品_IN.メーカーコード,
	M_FDBﾒｰｶｰ登録商品_IN.メーカープライベートコード,
	M_FDBﾒｰｶｰ登録商品_IN.共通商品コード,
	M_仕入先ｸﾞﾙｰﾌﾟ.関連仕入先CD 指定業者CD,
	M_FDBﾒｰｶｰ登録商品_IN.非公開ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.FDB取込ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.品質非公開ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.価格非公開ﾌﾗｸﾞ,
	0 企業公開商品ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.ﾕｰｻﾞID,
	M_FDBﾒｰｶｰ登録商品_IN.更新日付
FROM
	M_FDBﾒｰｶｰ登録商品_IN
INNER JOIN
	M_仕入先ｸﾞﾙｰﾌﾟ
	on M_FDBﾒｰｶｰ登録商品_IN.指定業者CD=M_仕入先ｸﾞﾙｰﾌﾟ.仕入先CD

UNION

SELECT
	M_FDBﾒｰｶｰ登録商品_IN.ASPITﾒｰｶｰCD,
	M_FDBﾒｰｶｰ登録商品_IN.メーカーコード,
	M_FDBﾒｰｶｰ登録商品_IN.メーカープライベートコード,
	M_FDBﾒｰｶｰ登録商品_IN.共通商品コード,
	M_FDBﾒｰｶｰ登録商品_IN.指定業者CD,
	M_FDBﾒｰｶｰ登録商品_IN.非公開ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.FDB取込ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.品質非公開ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.価格非公開ﾌﾗｸﾞ,
	0 企業公開商品ﾌﾗｸﾞ,
	M_FDBﾒｰｶｰ登録商品_IN.ﾕｰｻﾞID,
	M_FDBﾒｰｶｰ登録商品_IN.更新日付
FROM 
	M_FDBﾒｰｶｰ登録商品_IN
	
UNION

SELECT
    0 ASPITﾒｰｶｰCD,
	M_FDB公開商品設定.メーカーコード,
	M_FDB公開商品設定.メーカープライベートコード,
	M_FDB公開商品設定.共通商品コード,
	M_企業仕入先.仕入先CD 指定業者CD,
	0 非公開ﾌﾗｸﾞ,
        1 FDB取込ﾌﾗｸﾞ,
        MIN(M_FDB公開商品設定.品質非公開ﾌﾗｸﾞ) 品質非公開ﾌﾗｸﾞ,
        MIN(M_FDB公開商品設定.価格非公開ﾌﾗｸﾞ) 価格非公開ﾌﾗｸﾞ,
        1 企業公開商品ﾌﾗｸﾞ,
        MIN(M_FDB公開商品設定.ﾕｰｻﾞID) ﾕｰｻﾞID,
        MIN(M_FDB公開商品設定.更新日付) 更新日付 	
FROM 
	(SELECT M_FDB公開商品設定.企業CD,
	        M_FDB公開商品設定.業者CD,
	        M_FDB公開商品設定.メーカーコード,
	        M_FDB公開商品設定.メーカープライベートコード,
	        M_FDB公開商品設定.共通商品コード,
		    M_FDB公開商品設定.品質非公開ﾌﾗｸﾞ,
		    M_FDB公開商品設定.価格非公開ﾌﾗｸﾞ,
		 	M_FDB公開商品設定.ﾕｰｻﾞID,
			M_FDB公開商品設定.更新日付  
	   FROM M_FDB公開商品設定
	  WHERE M_FDB公開商品設定.仕入先CD = 0
	    AND M_FDB公開商品設定.企業CD   <> 0 
	    AND M_FDB公開商品設定.業者CD   = 0
	 )M_FDB公開商品設定

--公開する仕入先CDを取得--
INNER JOIN
	(SELECT M_企業仕入先.企業CD,
	        M_企業仕入先.仕入先CD
	   FROM M_企業仕入先	      
 INNER JOIN M_仕入先
	     ON M_企業仕入先.仕入先CD  = M_仕入先.仕入先CD
 INNER JOIN M_企業修正
         ON M_企業仕入先.企業CD    = M_企業修正.企業CD
	  WHERE M_仕入先.FDB使用区分   = 1
	 	AND M_仕入先.FINET使用区分 = 0
	 	AND M_企業修正.FDB加入区分 = 1
	 )M_企業仕入先
   ON M_FDB公開商品設定.企業CD = M_企業仕入先.企業CD
GROUP BY メーカーコード,メーカープライベートコード,共通商品コード,仕入先CD

GO



