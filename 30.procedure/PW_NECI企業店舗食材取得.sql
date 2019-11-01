if exists (select * from dbo.sysobjects where id = object_id(N'[PW_NECI企業店舗食材取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PW_NECI企業店舗食材取得
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PW_NECI企業店舗食材取得
     @intKigyoCd int          /* 企業コード */
    ,@intTenpoCd int          /* 店舗コード */
	,@vcrKikanFr varchar(19)  /* 期間Fr */
	,@vcrKikanTo varchar(19)  /* 期間To */
    ,@intGetsujiKbn int       /* 月次区分 */

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : PW_NECI企業店舗食材取得
//  版数　　 : 001
//  機能概要 : NEC-Iデータ連携　企業店舗食材抽出
//  引数　　 : @intKigyoCd 		int          :企業CD
//  　　　　 : @intTenpoCd 		int          :店舗CD
//  　　　　 : @vcrKikanFr  	varchar(19)  :期間Fr
//  　　　　 : @vcrKikanTo 		varchar(19)  :期間To
//  　　　　 : @intGetsujiKbn	int          :月次区分（使用してません）
//  備考　　 :
//  更新履歴 : 2008/08/20 新規作成 by 大庭
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/* SELECT文発行 */

SELECT 
	 VM_企業店舗食材WK.企業CD
	,VM_企業店舗食材WK.企業名称
	,VM_企業店舗食材WK.店舗CD
	,VM_企業店舗食材WK.店舗名称
	,convert(varchar, VM_企業店舗食材WK.企業食材CD) as 企業食材CD
	,VM_企業店舗食材WK.企業食材名称
	,VM_企業店舗食材WK.企業食材ｶﾅ名称
	,VM_企業店舗食材WK.半製品区分
	,VM_企業店舗食材WK.新仕入先開始日
	,M_業者企業食材.業者CD AS 仕入先CD
	,convert(varchar, M_業者企業食材.業者食材CD) as 業者食材CD
	,M_業者企業食材.業者食材名称
	,M_業者企業食材.業者食材ｶﾅ名称
	,M_業者企業食材.規格
	,M_業者企業食材.規格ｶﾅ名称
	,M_業者企業食材.取扱開始日
	,case when M_業者企業食材.取扱終了日 > M_業者企業食材.取引終了日 then
		M_業者企業食材.取引終了日 else M_業者企業食材.取扱終了日 end as 取扱終了日
	,M_業者企業食材.新単価開始日
	,M_業者企業食材.本部旧売価
	,M_業者企業食材.本部新売価
	,M_業者企業食材.店舗旧単価適用区分
	,M_業者企業食材.店舗新単価適用区分
	,CASE WHEN (FC区分=1 AND VM_企業店舗食材WK.配送部門CD=0) OR (配送FC=1 AND VM_企業店舗食材WK.配送部門CD<>0) THEN 
		CASE M_業者企業食材.店舗旧単価適用区分 
		WHEN 0 THEN ROUND(M_業者企業食材.本部旧売価*(1+M_業者企業食材.店舗旧売価/100)*100,0)/100
        WHEN 1 THEN M_業者企業食材.店舗旧売価+M_業者企業食材.本部旧売価
        ELSE M_業者企業食材.店舗旧売価 END
	 ELSE M_業者企業食材.本部旧売価 END 店舗旧売価
	,CASE WHEN (FC区分=1 AND VM_企業店舗食材WK.配送部門CD=0) OR (配送FC=1 AND VM_企業店舗食材WK.配送部門CD<>0) THEN 
		CASE M_業者企業食材.店舗新単価適用区分 
		WHEN 0 THEN ROUND(M_業者企業食材.本部新売価*(1+M_業者企業食材.店舗新売価/100)*100,0)/100
        WHEN 1 THEN M_業者企業食材.店舗新売価+M_業者企業食材.本部新売価
        ELSE M_業者企業食材.店舗新売価 END
	 ELSE M_業者企業食材.本部新売価 END 店舗新売価
	,M_業者企業食材.前回本部旧売価
	,M_業者企業食材.前回本部新売価
	,M_業者企業食材.前回店舗旧売価
	,M_業者企業食材.前回店舗新売価
	,M_業者企業食材.業者本部旧売価
	,M_業者企業食材.業者本部新売価
	,M_業者企業食材.業者店舗旧売価
	,M_業者企業食材.業者店舗新売価
	,M_業者企業食材.業者前回本部旧売価
	,M_業者企業食材.業者前回本部新売価
	,M_業者企業食材.業者前回店舗旧売価
	,M_業者企業食材.業者前回店舗新売価
	,M_業者企業食材.業者店舗旧単価適用区分
	,M_業者企業食材.業者店舗新単価適用区分
	,M_業者企業食材.単価単位
	,M_業者企業食材.発注入数
	,M_業者企業食材.発注単位
	,M_業者企業食材.消費税区分
	,M_業者企業食材.発注区分
	,M_業者企業食材.諸口区分
	,M_業者企業食材.相場品区分
	,M_業者企業食材.新二次店開始日
	,M_業者企業食材.二次店仕入先CD
	,M_業者企業食材.新二次店仕入先CD AS 二次店新仕入先CD
	,M_業者企業食材.配送ﾊﾟﾀｰﾝCD
	,新M_業者企業食材.業者CD AS 新仕入先CD
	,convert(varchar, 新M_業者企業食材.業者食材CD) AS 新業者食材CD
	,新M_業者企業食材.業者食材名称 新業者食材名称 
	,新M_業者企業食材.業者食材ｶﾅ名称 新業者食材ｶﾅ名称
	,新M_業者企業食材.規格	新規格
	,新M_業者企業食材.規格ｶﾅ名称 新規格ｶﾅ名称
	,新M_業者企業食材.取扱開始日 新取扱開始日
	,case when 新M_業者企業食材.取扱終了日 > 新M_業者企業食材.取引終了日 then
		新M_業者企業食材.取引終了日 else 新M_業者企業食材.取扱終了日 end as 新取扱終了日
	,新M_業者企業食材.新単価開始日 新新単価開始日
	,新M_業者企業食材.本部旧売価 新本部旧売価
	,新M_業者企業食材.本部新売価 新本部新売価
	,新M_業者企業食材.店舗旧単価適用区分 新店舗旧単価適用区分
	,新M_業者企業食材.店舗新単価適用区分 新店舗新単価適用区分
	,CASE WHEN (FC区分=1 AND VM_企業店舗食材WK.配送部門CD=0) OR (配送FC=1 AND VM_企業店舗食材WK.配送部門CD<>0) THEN 
		CASE 新M_業者企業食材.店舗旧単価適用区分 
		WHEN 0 THEN ROUND(新M_業者企業食材.本部旧売価*(1+新M_業者企業食材.店舗旧売価/100)*100,0)/100
        WHEN 1 THEN 新M_業者企業食材.店舗旧売価+新M_業者企業食材.本部旧売価
        ELSE 新M_業者企業食材.店舗旧売価 END
	 ELSE 新M_業者企業食材.本部旧売価 END 新店舗旧売価
	,CASE WHEN (FC区分=1 AND VM_企業店舗食材WK.配送部門CD=0) OR (配送FC=1 AND VM_企業店舗食材WK.配送部門CD<>0) THEN 
		CASE 新M_業者企業食材.店舗新単価適用区分 
		WHEN 0 THEN ROUND(新M_業者企業食材.本部新売価*(1+新M_業者企業食材.店舗新売価/100)*100,0)/100
        WHEN 1 THEN 新M_業者企業食材.店舗新売価+新M_業者企業食材.本部新売価
        ELSE 新M_業者企業食材.店舗新売価 END
	 ELSE 新M_業者企業食材.本部新売価 END 新店舗新売価
	,新M_業者企業食材.前回本部旧売価 新前回本部旧売価
	,新M_業者企業食材.前回本部新売価 新前回本部新売価
	,新M_業者企業食材.前回店舗旧売価 新前回店舗旧売価
	,新M_業者企業食材.前回店舗新売価 新前回店舗新売価
	,新M_業者企業食材.業者本部旧売価 新業者本部旧売価
	,新M_業者企業食材.業者本部新売価 新業者本部新売価
	,新M_業者企業食材.業者店舗旧売価 新業者店舗旧売価
	,新M_業者企業食材.業者店舗新売価 新業者店舗新売価
	,新M_業者企業食材.業者前回本部旧売価 新業者前回本部旧売価
	,新M_業者企業食材.業者前回本部新売価 新業者前回本部新売価
	,新M_業者企業食材.業者前回店舗旧売価 新業者前回店舗旧売価
	,新M_業者企業食材.業者前回店舗新売価 新業者前回店舗新売価
	,新M_業者企業食材.業者店舗旧単価適用区分 新業者店舗旧単価適用区分
	,新M_業者企業食材.業者店舗新単価適用区分 新業者店舗新単価適用区分
	,新M_業者企業食材.単価単位 新単価単位
	,新M_業者企業食材.発注入数 新発注入数
	,新M_業者企業食材.発注単位 新発注単位
	,新M_業者企業食材.消費税区分 新消費税区分
	,新M_業者企業食材.発注区分 新発注区分
	,新M_業者企業食材.諸口区分 新諸口区分
	,新M_業者企業食材.相場品区分 新相場品区分
	,新M_業者企業食材.新二次店開始日 新新二次店開始日
	,新M_業者企業食材.二次店仕入先CD 新二次店仕入先CD
	,新M_業者企業食材.新二次店仕入先CD 新二次店新仕入先CD
	,新M_業者企業食材.配送ﾊﾟﾀｰﾝCD 新配送ﾊﾟﾀｰﾝCD
	,VM_企業店舗食材WK.大分類CD
	,VM_企業店舗食材WK.中分類CD
	,VM_企業店舗食材WK.配送区分
	, case when VM_企業店舗食材WK.配送部門CD = VM_企業店舗食材WK.店舗CD then 0 else VM_企業店舗食材WK.配送部門CD end as 配送部門CD
	,VM_企業店舗食材WK.調理単位CD
	,VM_企業店舗食材WK.廃棄率
	,VM_企業店舗食材WK.仕入区分
	,VM_企業店舗食材WK.経費区分
	,VM_企業店舗食材WK.棚番CD
	,VM_企業店舗食材WK.本部在庫単位
	,VM_企業店舗食材WK.本部発注単位
	,VM_企業店舗食材WK.本部入数
	,VM_企業店舗食材WK.振替単価
	,VM_企業店舗食材WK.振替単価適用区分
	,VM_企業店舗食材WK.新振替単価
	,VM_企業店舗食材WK.新振替単価適用区分
	,VM_企業店舗食材WK.新振替単価開始日
	,VM_企業店舗食材WK.半製品原価
	,VM_企業店舗食材WK.本部配送ﾊﾟﾀｰﾝCD
	,VM_企業店舗食材WK.更新日付
	,M_業者企業食材.店舗旧売価 元店舗旧売価
	,M_業者企業食材.店舗新売価 元店舗新売価
	,新M_業者企業食材.店舗旧売価 新元店舗旧売価
	,新M_業者企業食材.店舗新売価 新元店舗新売価
	,VM_企業店舗食材WK.調理倍率 

FROM 
	(SELECT VM_企業店舗食材TMP.* FROM
	(SELECT M_店舗.企業CD
	       ,M_企業.企業名称
	       ,M_店舗.店舗CD
	       ,M_企業食材.企業食材CD
	       ,M_店舗.業態CD
	       ,M_企業食材.企業食材名称
	       ,M_企業食材.企業食材ｶﾅ名称
	       ,M_企業食材.半製品区分
	       ,M_店舗.店舗名称
	       ,M_企業食材.更新日付
	       ,CASE
	            WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.新仕入先開始日
	            WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.新仕入先開始日 IS NOT NULL THEN M_食材地区単価.新仕入先開始日
	            ELSE M_企業食材.新仕入先開始日
	        END 新仕入先開始日
	       ,CASE
	            WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.旧食材ID
	            WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.旧食材ID IS NOT NULL THEN M_食材地区単価.旧食材ID
	            ELSE M_企業食材.旧食材ID
	        END 旧食材ID
	       ,CASE
	            WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN M_食材店舗単価.新食材ID
	            WHEN M_食材店舗単価.新仕入先開始日 IS NULL AND M_食材地区単価.新食材ID IS NOT NULL THEN M_食材地区単価.新食材ID
	            ELSE M_企業食材.新食材ID
	        END 新食材ID
	       ,M_企業食材.大分類CD
	       ,M_企業食材.中分類CD
	       ,M_企業食材.配送区分
	       ,CASE WHEN M_企業食材.配送区分=1 THEN IsNull(M_配送店舗設定.配送部門CD,0) ELSE M_企業食材.配送部門CD END 配送部門CD
	       ,M_企業食材.調理単位CD
	       ,M_企業食材.廃棄率
	       ,M_企業食材.仕入区分
	       ,M_企業食材.経費区分
	       ,M_企業食材.棚番CD
	       ,M_企業食材.本部在庫単位
	       ,M_企業食材.本部発注単位
	       ,M_企業食材.本部入数
	       ,M_企業食材.振替単価
	       ,M_企業食材.振替単価適用区分
	       ,M_企業食材.新振替単価
	       ,M_企業食材.新振替単価適用区分
	       ,M_企業食材.新振替単価開始日
	       ,M_企業食材.半製品原価
	       ,M_企業食材.本部配送ﾊﾟﾀｰﾝCD
	       ,M_企業食材.調理倍率
	       ,M_店舗.FC区分
	       ,M_食材地区単価.更新日付 as 地区単価更新日付
	       ,M_食材店舗単価.更新日付 as 店舗単価更新日付
	 FROM M_店舗 
	 INNER JOIN M_企業食材 
	    ON M_店舗.企業CD=M_企業食材.企業CD 
	 LEFT JOIN M_食材地区単価 
	    ON M_店舗.企業CD=M_食材地区単価.企業CD 
	   AND M_店舗.地区CD=M_食材地区単価.地区CD 
	   AND M_企業食材.企業食材CD=M_食材地区単価.企業食材CD
	 LEFT JOIN M_食材店舗単価 
	    ON M_店舗.企業CD=M_食材店舗単価.企業CD 
	   AND M_店舗.店舗CD=M_食材店舗単価.店舗CD 
	   AND M_企業食材.企業食材CD=M_食材店舗単価.企業食材CD
	 LEFT JOIN M_配送店舗設定 
	    ON M_店舗.企業CD=M_配送店舗設定.企業CD 
	   AND M_店舗.店舗CD=M_配送店舗設定.店舗CD 
	 INNER JOIN M_企業 ON M_店舗.企業CD = M_企業.企業CD) AS VM_企業店舗食材TMP

	LEFT JOIN (SELECT * FROM M_使用食材選択 WHERE 区分=0) WK_業態食材
	   ON VM_企業店舗食材TMP.企業CD=WK_業態食材.企業CD
	  AND VM_企業店舗食材TMP.業態CD=WK_業態食材.KeyCD
	  AND VM_企業店舗食材TMP.企業食材CD=WK_業態食材.企業食材CD

	LEFT JOIN (SELECT * FROM M_使用食材選択 WHERE 区分=1) WK_店舗食材
	   ON VM_企業店舗食材TMP.企業CD=WK_店舗食材.企業CD
	  AND VM_企業店舗食材TMP.店舗CD=WK_店舗食材.KeyCD
	  AND VM_企業店舗食材TMP.企業食材CD=WK_店舗食材.企業食材CD

	WHERE WK_業態食材.企業食材CD IS NULL
	  AND WK_店舗食材.企業食材CD IS NULL

) AS VM_企業店舗食材WK 

LEFT JOIN 
	(SELECT M_業者企業食材.*,M_店舗仕入先選択.店舗CD, isnull(M_店舗仕入先選択.取引終了日, '9999/99/99') as 取引終了日
	 FROM M_業者企業食材 
	 INNER JOIN M_店舗仕入先選択
	    ON M_業者企業食材.企業CD=M_店舗仕入先選択.企業CD
	   AND M_業者企業食材.業者CD=M_店舗仕入先選択.仕入先CD) M_業者企業食材
    ON M_業者企業食材.食材ID=VM_企業店舗食材WK.旧食材ID 
   AND M_業者企業食材.企業CD=VM_企業店舗食材WK.企業CD
   AND M_業者企業食材.店舗CD=CASE WHEN VM_企業店舗食材WK.配送部門CD<>0 THEN VM_企業店舗食材WK.配送部門CD ELSE VM_企業店舗食材WK.店舗CD END

LEFT JOIN
	(SELECT M_業者企業食材.*,M_店舗仕入先選択.店舗CD, isnull(M_店舗仕入先選択.取引終了日, '9999/99/99') as 取引終了日
	 FROM M_業者企業食材 
	 INNER JOIN M_店舗仕入先選択
	    ON M_業者企業食材.企業CD=M_店舗仕入先選択.企業CD 
	   AND M_業者企業食材.業者CD=M_店舗仕入先選択.仕入先CD) 新M_業者企業食材
   ON 新M_業者企業食材.食材ID=VM_企業店舗食材WK.新食材ID
  AND 新M_業者企業食材.企業CD=VM_企業店舗食材WK.企業CD
  AND 新M_業者企業食材.店舗CD=CASE WHEN VM_企業店舗食材WK.配送部門CD<>0 THEN VM_企業店舗食材WK.配送部門CD ELSE VM_企業店舗食材WK.店舗CD END
  AND IsNull(VM_企業店舗食材WK.新食材ID,0)<>0

LEFT JOIN 
	(SELECT 企業CD,店舗CD,FC区分 配送FC FROM M_店舗 WHERE 店舗区分=2) WK_配送
   ON VM_企業店舗食材WK.企業CD=WK_配送.企業CD
  AND VM_企業店舗食材WK.配送部門CD=WK_配送.店舗CD 

WHERE ((VM_企業店舗食材WK.半製品区分=0 AND NOT(M_業者企業食材.業者CD IS NULL AND 新M_業者企業食材.業者CD IS NULL)) 
	    OR VM_企業店舗食材WK.半製品区分=1)
and 	 VM_企業店舗食材WK.企業CD = CONVERT(varchar,@intKigyoCd) 
and 	 VM_企業店舗食材WK.店舗CD = CONVERT(varchar,@intTenpoCd) 
and   (
		isnull(更新日付,'')  >= @vcrKikanFr or 
		isnull(M_業者企業食材.企業反映日付,'')  >= @vcrKikanFr or 
		isnull(新M_業者企業食材.企業反映日付,'')  >= @vcrKikanFr or 
		isnull(M_業者企業食材.新規作成日時,'')  >= @vcrKikanFr or 
		isnull(新M_業者企業食材.新規作成日時,'')  >= @vcrKikanFr or 
		isnull(地区単価更新日付,'')  >= @vcrKikanFr or 
		isnull(店舗単価更新日付,'')  >= @vcrKikanFr
		) and (
		isnull(更新日付,'9999/99/99')  < @vcrKikanTo or
		isnull(M_業者企業食材.企業反映日付,'9999/99/99')  < @vcrKikanTo or
		isnull(新M_業者企業食材.企業反映日付,'9999/99/99')  < @vcrKikanTo or
		isnull(M_業者企業食材.新規作成日時,'9999/99/99')  < @vcrKikanTo or
		isnull(新M_業者企業食材.新規作成日時,'9999/99/99')  < @vcrKikanTo or 
		isnull(地区単価更新日付,'')  >= @vcrKikanFr or 
		isnull(店舗単価更新日付,'')  >= @vcrKikanFr
	  )

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO