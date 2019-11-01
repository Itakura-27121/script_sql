if exists (select * from sysobjects where id = object_id('PI_顧客ｻﾌﾞ2作成') and sysstat & 0xf = 4)
	drop procedure PI_顧客ｻﾌﾞ2作成
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PI_顧客ｻﾌﾞ2作成
//  版数        : 001
//  機能概要    : PI_顧客ｻﾌﾞ2作成
//  引数        : 
//  戻り値      : 
//  備考        : 
//  更新履歴    : 2011/03/07 Ver 1.0  by 土井
//				: 2011/03/28 Ver 1.1  by 宮本 M_宅配システム管理のデータが無い場合は処理終了とする
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE PROCEDURE PI_顧客ｻﾌﾞ2作成

AS

SET NoCount ON

/* 共通変数 */
DECLARE @intCnt		int 			/* M_宅配システム管理のデータ数 */

/* M_宅配システム管理が存在するか？ */
SET @intCnt = 0
SELECT 
	@intCnt = COUNT(企業CD)
FROM 
	M_宅配システム管理
WHERE 
	ﾛｰｶﾙﾃﾞｰﾀ取込時間 >= dateadd(mi,-30,getdate())

/* M_宅配システム管理のデータが存在する場合のみ I_顧客ｻﾌﾞ2の削除・作成を行う 2011/03/28 by miyamoto */
IF @intCnt <> 0 
BEGIN
	/* I_顧客ｻﾌﾞ2 削除 */
	TRUNCATE TABLE I_顧客ｻﾌﾞ2

	/* I_顧客ｻﾌﾞ2 作成(登録番号1) */
	INSERT INTO I_顧客ｻﾌﾞ2 (企業CD,店舗CD,顧客CD,登録番号1,ﾕｰｻﾞID,更新日付)
	SELECT 企業CD,店舗CD,顧客CD,電話番号,ﾕｰｻﾞID,更新日付 FROM(
	SELECT row_number() over (partition by 企業CD,店舗CD,顧客CD order by 電話番号) 登録番号区分,* FROM I_顧客ｻﾌﾞ) TMP_顧客ｻﾌﾞ
	WHERE 登録番号区分=1	


	/* I_顧客ｻﾌﾞ2 更新(登録番号2) */
	UPDATE I_顧客ｻﾌﾞ2
	SET 登録番号2=電話番号
	FROM I_顧客ｻﾌﾞ2
	INNER JOIN I_顧客ｻﾌﾞ 
	ON I_顧客ｻﾌﾞ2.企業CD=I_顧客ｻﾌﾞ.企業CD
	AND I_顧客ｻﾌﾞ2.店舗CD=I_顧客ｻﾌﾞ.店舗CD
	AND I_顧客ｻﾌﾞ2.顧客CD=I_顧客ｻﾌﾞ.顧客CD
	AND I_顧客ｻﾌﾞ2.登録番号1<>I_顧客ｻﾌﾞ.電話番号
END




