package com.project2.member;

public class memberDTO {
	private int memberIdx;
    private String userId;
    private String userPw;
    private String userName;
    private String role;

    public memberDTO() {}

    public String getUserId() {
        return userId;
    }
    public void setUserId(String userId) {
        this.userId = userId;
    }

    public String getUserPw() {
        return userPw;
    }
    public void setUserPw(String userPw) {
        this.userPw = userPw;
    }

    public String getUserName() {
        return userName;
    }
    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getRole() {
        return role;
    }
    public void setRole(String role) {
        this.role = role;
    }

	public int getMemberIdx() {
		return memberIdx;
	}

	public void setMemberIdx(int memberIdx) {
		this.memberIdx = memberIdx;
	}

	public memberDTO(int memberIdx, String userId, String userPw, String userName, String role) {
		super();
		this.memberIdx = memberIdx;
		this.userId = userId;
		this.userPw = userPw;
		this.userName = userName;
		this.role = role;
	}


}
