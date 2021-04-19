SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

if exists (select * from dbo.sysobjects where id = object_id(N'[PH_発注締対象店舗取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PH_発注締対象店舗取得
GO

CREATE             PROCEDURE PH_発注締対象店舗取得
			@apstrSyoriTime			VARCHAR(5)						--処理起動時間
			,@apintYoubiKbn			VARCHAR(1)						--発注曜日区分
			,@apstrHattyuDay			VARCHAR(10)					--発注日
AS

--************************************************************************
--******  関数名		: PH_発注締対象店舗取得
--******  版数		    : 001
--******  機能概要   	: 発注締対象店舗データの取得
--******  引数	    	: 
--******  戻り値		:
--******  備考	    	:
--******  更新履歴　	: Rev 1.0.0   2002/06/07 Ver 001 by 山村
--******  更新履歴　	: Rev 5.7.19  2005/07/19 Ver 002 by 山村
--******  更新履歴　	: Rev 5.10.03 2005/10/03 当日納品区分をSELECT項目に追加 by 山村
--******  更新履歴　	: Rev 7.1.15  2007/1/15 営業所日付指定時のJOIN部バグ修正 by 山村
--******  更新履歴　	: Rev 21.4.15 No.220 受注お知らせメール送信対象の修正（s-1095） by 松尾
--************************************************************************


SELECT DISTINCT
WK_ﾒｲﾝ.企業CD,
WK_ﾒｲﾝ.店舗CD,
WK_ﾒｲﾝ.仕入先CD,
WK_ﾒｲﾝ.営業所CD,
IsNull(WK_店舗日付.発注締時間,
       IsNull(WK_店舗日付全.発注締時間,
       IsNull(WK_営業所日付.発注締時間,
       IsNull(WK_営業所日付全.発注締時間,
       IsNull(WK_全企営業所日付.発注締時間,
       IsNull(WK_全企営業所日付全.発注締時間,
       IsNull(WK_企業日付.発注締時間,
       IsNull(WK_企業日付全.発注締時間,
       IsNull(WK_仕入先日付.発注締時間,
       IsNull(WK_仕入先日付全.発注締時間,
       IsNull(WK_店舗曜日.発注締時間,
       IsNull(WK_営業所曜日.発注締時間,
       IsNull(WK_企業曜日.発注締時間,
       WK_ﾒｲﾝ.発注締時間))))))))))))) 締時間,
WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD,
WK_ﾒｲﾝ.仕入先略称,
IsNull(WK_店舗日付.当日納品区分,
       IsNull(WK_店舗日付全.当日納品区分,
       IsNull(WK_営業所日付.当日納品区分,
       IsNull(WK_営業所日付全.当日納品区分,
       IsNull(WK_全企営業所日付.当日納品区分,
       IsNull(WK_全企営業所日付全.当日納品区分,
       IsNull(WK_企業日付.当日納品区分,
       IsNull(WK_企業日付全.当日納品区分,
       IsNull(WK_仕入先日付.当日納品区分,
       IsNull(WK_仕入先日付全.当日納品区分,
       IsNull(WK_店舗曜日.当日納品区分,
       IsNull(WK_営業所曜日.当日納品区分,
       IsNull(WK_企業曜日.当日納品区分,
       WK_ﾒｲﾝ.区分))))))))))))) 当日納品区分
FROM 
	(SELECT WK_企業仕入先.企業CD,M_店舗仕入先選択.店舗CD,M_店舗仕入先選択.仕入先CD,仕入先略称,M_仕入先営業所設定.営業所CD,
                       WK_企業仕入先.発注締時間,IsNull(WK_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝCD,0) 配送ﾊﾟﾀｰﾝCD,区分
	FROM 
	         (SELECT 企業CD,仕入先CD,仕入先略称,0 AS 区分,発注締時間 FROM M_企業仕入先 
	 	UNION 
	          SELECT 企業CD,仕入先CD,仕入先略称,1 AS 区分,'' 発注締時間 FROM M_企業仕入先) WK_企業仕入先
	INNER JOIN  M_店舗仕入先選択 
	          ON  WK_企業仕入先.企業CD = M_店舗仕入先選択.企業CD 
	         AND WK_企業仕入先.仕入先CD = M_店舗仕入先選択.仕入先CD
	LEFT  JOIN 
	        (SELECT 企業CD,仕入先CD,0 配送ﾊﾟﾀｰﾝCD FROM M_企業仕入先
                   UNION
	         SELECT 企業CD,仕入先CD,配送ﾊﾟﾀｰﾝCD FROM M_仕入先配送ﾊﾟﾀｰﾝ) WK_配送ﾊﾟﾀｰﾝ
	         ON  M_店舗仕入先選択.企業CD = WK_配送ﾊﾟﾀｰﾝ.企業CD 
	         AND M_店舗仕入先選択.仕入先CD = WK_配送ﾊﾟﾀｰﾝ.仕入先CD
	LEFT  JOIN M_仕入先営業所設定 
	         ON  M_店舗仕入先選択.企業CD = M_仕入先営業所設定.企業CD 
	         AND M_店舗仕入先選択.店舗CD = M_仕入先営業所設定.店舗CD 
	        AND M_店舗仕入先選択.仕入先CD = M_仕入先営業所設定.仕入先CD) WK_ﾒｲﾝ
LEFT  JOIN (SELECT 企業CD,仕入先CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 WHERE 店舗CD=0 AND 営業所CD=0 AND 発注曜日=@apintYoubiKbn) WK_企業曜日
	ON WK_ﾒｲﾝ.企業CD = WK_企業曜日.企業CD 
	AND WK_ﾒｲﾝ.仕入先CD = WK_企業曜日.仕入先CD 
	AND WK_ﾒｲﾝ.区分 = WK_企業曜日.当日納品区分 
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_企業曜日.配送ﾊﾟﾀｰﾝCD
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 WHERE 発注曜日=@apintYoubiKbn) WK_営業所曜日
	ON WK_ﾒｲﾝ.企業CD = WK_営業所曜日.企業CD 
	AND WK_ﾒｲﾝ.仕入先CD = WK_営業所曜日.仕入先CD 
	AND WK_ﾒｲﾝ.営業所CD = WK_営業所曜日.営業所CD 
	AND WK_ﾒｲﾝ.区分 = WK_営業所曜日.当日納品区分
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_営業所曜日.配送ﾊﾟﾀｰﾝCD
LEFT  JOIN (SELECT 企業CD,仕入先CD,店舗CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 WHERE 発注曜日=@apintYoubiKbn) WK_店舗曜日	
	ON WK_ﾒｲﾝ.企業CD = WK_店舗曜日.企業CD 
	AND WK_ﾒｲﾝ.仕入先CD = WK_店舗曜日.仕入先CD 
	AND WK_ﾒｲﾝ.店舗CD = WK_店舗曜日.店舗CD 
	AND WK_ﾒｲﾝ.区分 = WK_店舗曜日.当日納品区分
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_店舗曜日.配送ﾊﾟﾀｰﾝCD
LEFT  JOIN (SELECT 企業CD,仕入先CD,当日納品区分,発注締時間 FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 企業CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_仕入先日付全
	ON WK_ﾒｲﾝ.仕入先CD = WK_仕入先日付全.仕入先CD 
	AND WK_ﾒｲﾝ.区分 = WK_仕入先日付全.当日納品区分 
LEFT  JOIN (SELECT 企業CD,仕入先CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 企業CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_仕入先日付
	ON WK_ﾒｲﾝ.仕入先CD = WK_仕入先日付.仕入先CD 
	AND WK_ﾒｲﾝ.区分 = WK_仕入先日付.当日納品区分 	
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_仕入先日付.配送ﾊﾟﾀｰﾝCD 
LEFT  JOIN (SELECT 企業CD,仕入先CD,当日納品区分,発注締時間 FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_企業日付全
	ON WK_ﾒｲﾝ.企業CD = WK_企業日付全.企業CD
	AND WK_ﾒｲﾝ.仕入先CD = WK_企業日付全.仕入先CD 
	AND WK_ﾒｲﾝ.区分 = WK_企業日付全.当日納品区分 	
LEFT  JOIN (SELECT 企業CD,仕入先CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_企業日付
	ON WK_ﾒｲﾝ.企業CD = WK_企業日付.企業CD
	AND WK_ﾒｲﾝ.仕入先CD = WK_企業日付.仕入先CD 
	AND WK_ﾒｲﾝ.区分 = WK_企業日付.当日納品区分 
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_企業日付.配送ﾊﾟﾀｰﾝCD 
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間 FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_全営業所日付全
	ON WK_ﾒｲﾝ.仕入先CD = WK_全営業所日付全.仕入先CD 
	AND WK_ﾒｲﾝ.企業CD = WK_全営業所日付全.企業CD 
	AND WK_ﾒｲﾝ.区分 = WK_全営業所日付全.当日納品区分 	
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 営業所CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_全営業所日付
	ON WK_ﾒｲﾝ.仕入先CD = WK_全営業所日付.仕入先CD 
	AND WK_ﾒｲﾝ.企業CD = WK_全営業所日付.企業CD 
	AND WK_ﾒｲﾝ.区分 = WK_全営業所日付.当日納品区分 
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_全営業所日付.配送ﾊﾟﾀｰﾝCD 
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間 FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 企業CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_全企営業所日付全
	ON WK_ﾒｲﾝ.仕入先CD = WK_全企営業所日付全.仕入先CD 
	AND WK_ﾒｲﾝ.営業所CD = WK_全企営業所日付全.営業所CD 
	AND WK_ﾒｲﾝ.区分 = WK_全企営業所日付全.当日納品区分 	
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 企業CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_全企営業所日付
	ON WK_ﾒｲﾝ.仕入先CD = WK_全企営業所日付.仕入先CD 
	AND WK_ﾒｲﾝ.営業所CD = WK_全企営業所日付.営業所CD 
	AND WK_ﾒｲﾝ.区分 = WK_全企営業所日付.当日納品区分 
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_全企営業所日付.配送ﾊﾟﾀｰﾝCD 
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間 FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_営業所日付全
	ON WK_ﾒｲﾝ.企業CD = WK_営業所日付全.企業CD
	AND  WK_ﾒｲﾝ.仕入先CD = WK_営業所日付全.仕入先CD 
	AND WK_ﾒｲﾝ.営業所CD = WK_営業所日付全.営業所CD 
	AND WK_ﾒｲﾝ.区分 = WK_営業所日付全.当日納品区分 	
LEFT  JOIN (SELECT 企業CD,仕入先CD,営業所CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 
                 WHERE 店舗CD=0 AND 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_営業所日付
	ON WK_ﾒｲﾝ.企業CD = WK_営業所日付.企業CD
	AND WK_ﾒｲﾝ.仕入先CD = WK_営業所日付.仕入先CD 
	AND WK_ﾒｲﾝ.営業所CD = WK_営業所日付.営業所CD 
	AND WK_ﾒｲﾝ.区分 = WK_営業所日付.当日納品区分 
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_営業所日付.配送ﾊﾟﾀｰﾝCD 
LEFT  JOIN (SELECT 企業CD,仕入先CD,店舗CD,当日納品区分,発注締時間 FROM M_発注締時間 WHERE 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD=99999) WK_店舗日付全
	ON WK_ﾒｲﾝ.企業CD = WK_店舗日付全.企業CD 
	AND WK_ﾒｲﾝ.仕入先CD = WK_店舗日付全.仕入先CD 
	AND WK_ﾒｲﾝ.店舗CD = WK_店舗日付全.店舗CD 
	AND WK_ﾒｲﾝ.区分 = WK_店舗日付全.当日納品区分
LEFT  JOIN (SELECT 企業CD,仕入先CD,店舗CD,当日納品区分,発注締時間,配送ﾊﾟﾀｰﾝCD FROM M_発注締時間 WHERE 発注日=@apstrHattyuDay AND 配送ﾊﾟﾀｰﾝCD<>99999) WK_店舗日付
	ON WK_ﾒｲﾝ.企業CD = WK_店舗日付.企業CD 
	AND WK_ﾒｲﾝ.仕入先CD = WK_店舗日付.仕入先CD 
	AND WK_ﾒｲﾝ.店舗CD = WK_店舗日付.店舗CD 
	AND WK_ﾒｲﾝ.区分 = WK_店舗日付.当日納品区分
	AND WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD = WK_店舗日付.配送ﾊﾟﾀｰﾝCD 
where
IsNull(WK_店舗日付.発注締時間,
       IsNull(WK_店舗日付全.発注締時間,
       IsNull(WK_営業所日付.発注締時間,
       IsNull(WK_営業所日付全.発注締時間,
       IsNull(WK_全企営業所日付.発注締時間,
       IsNull(WK_全企営業所日付全.発注締時間,
       IsNull(WK_企業日付.発注締時間,
       IsNull(WK_企業日付全.発注締時間,
       IsNull(WK_仕入先日付.発注締時間,
       IsNull(WK_仕入先日付全.発注締時間,
       IsNull(WK_店舗曜日.発注締時間,
       IsNull(WK_営業所曜日.発注締時間,
       IsNull(WK_企業曜日.発注締時間,
       WK_ﾒｲﾝ.発注締時間))))))))))))) =@apstrSyoriTime
ORDER BY 
WK_ﾒｲﾝ.企業CD,
WK_ﾒｲﾝ.店舗CD,
WK_ﾒｲﾝ.仕入先CD,
WK_ﾒｲﾝ.営業所CD,
WK_ﾒｲﾝ.配送ﾊﾟﾀｰﾝCD


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

