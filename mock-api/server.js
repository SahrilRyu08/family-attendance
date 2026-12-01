
const express = require("express");
const cors = require("cors");
const crypto = require("crypto");

const app = express();
const PORT = 3000;
const API_PREFIX = "/api/v1";

app.use(cors());
app.use(express.json());

const now = () => new Date().toISOString();
const createId = (prefix) =>
    `${prefix}-${crypto.randomUUID().slice(0, 8).toUpperCase()}`;

// ======================================================
// SAMPLE DATA
// ======================================================

const users = [
    {
        id: "USR-001",
        email: "admin@familyattendance.test",
        password: "Admin123!",
        fullName: "Family Administrator",
        role: "FAMILY_ADMIN",
        status: "ACTIVE"
    },
    {
        id: "USR-002",
        email: "committee@familyattendance.test",
        password: "Committee123!",
        fullName: "Event Committee",
        role: "EVENT_COMMITTEE",
        status: "ACTIVE"
    },
    {
        id: "USR-003",
        email: "member@familyattendance.test",
        password: "Member123!",
        fullName: "Ahmad Saepuloh",
        role: "FAMILY_MEMBER",
        status: "ACTIVE"
    }
];

const members = [
    {
        id: "MBR-001",
        familyId: "FAM-001",
        memberNumber: "001",
        fullName: "Ahmad Saepuloh",
        gender: "MALE",
        birthDate: "2000-05-15",
        phoneNumber: "081234567890",
        status: "ACTIVE",
        qrToken: "QR-AHMAD-001",
        createdAt: now()
    },
    {
        id: "MBR-002",
        familyId: "FAM-001",
        memberNumber: "002",
        fullName: "Siti Aminah",
        gender: "FEMALE",
        birthDate: "1998-03-12",
        phoneNumber: "081234567891",
        status: "ACTIVE",
        qrToken: "QR-SITI-002",
        createdAt: now()
    },
    {
        id: "MBR-003",
        familyId: "FAM-001",
        memberNumber: "003",
        fullName: "Budi Saepuloh",
        gender: "MALE",
        birthDate: "1995-07-20",
        phoneNumber: "081234567892",
        status: "ACTIVE",
        qrToken: "QR-BUDI-003",
        createdAt: now()
    }
];

const events = [
    {
        id: "EVT-001",
        familyId: "FAM-001",
        name: "Silaturahmi Keluarga Besar",
        description: "Pertemuan keluarga tahunan",
        startAt: "2027-01-10T08:00:00+07:00",
        endAt: "2027-01-10T16:00:00+07:00",
        location: "Bandung",
        status: "ONGOING",
        committeeIds: ["USR-002"],
        createdAt: now()
    }
];

const attendances = [];

// Simulated session store.
// This is not a production-grade authentication implementation.
const sessions = new Map();

// ======================================================
// RESPONSE HELPERS
// ======================================================

function success(res, message, data, statusCode = 200) {
    return res.status(statusCode).json({
        success: true,
        message,
        data
    });
}

function failure(res, message, errorCode, statusCode = 400) {
    return res.status(statusCode).json({
        success: false,
        message,
        errorCode
    });
}

function publicMember(member) {
    const { qrToken, ...safeMember } = member;
    return safeMember;
}

// ======================================================
// AUTHENTICATION MIDDLEWARE
// ======================================================

function authenticate(req, res, next) {
    const header = req.headers.authorization;

    if (!header || !header.startsWith("Bearer ")) {
        return failure(
            res,
            "Authentication required",
            "UNAUTHORIZED",
            401
        );
    }

    const token = header.substring(7);
    const session = sessions.get(token);

    if (!session) {
        return failure(
            res,
            "Invalid or expired token",
            "INVALID_TOKEN",
            401
        );
    }

    const user = users.find(
        (item) => item.id === session.userId
    );

    if (!user || user.status !== "ACTIVE") {
        return failure(
            res,
            "User is inactive",
            "USER_INACTIVE",
            401
        );
    }

    req.user = user;
    next();
}

// ======================================================
// AUTHORIZATION MIDDLEWARE
// ======================================================

function allowRoles(...roles) {
    return (req, res, next) => {
        if (!roles.includes(req.user.role)) {
            return failure(
                res,
                "You do not have permission",
                "FORBIDDEN",
                403
            );
        }

        next();
    };
}

// ======================================================
// HEALTH CHECK
// ======================================================

app.get("/health", (req, res) => {
    return success(res, "Mock API is running", {
        service: "Family Attendance Mock API",
        status: "UP",
        timestamp: now()
    });
});

// ======================================================
// 1. AUTHENTICATION
// ======================================================

app.post(`${API_PREFIX}/auth/login`, (req, res) => {
    const { email, password } = req.body;

    if (!email || !password) {
        return failure(
            res,
            "Email and password are required",
            "VALIDATION_ERROR",
            400
        );
    }

    const user = users.find(
        (item) =>
            item.email === email &&
            item.password === password &&
            item.status === "ACTIVE"
    );

    if (!user) {
        return failure(
            res,
            "Invalid email or password",
            "INVALID_CREDENTIALS",
            401
        );
    }

    const accessToken = crypto.randomBytes(32).toString("hex");

    sessions.set(accessToken, {
        userId: user.id,
        createdAt: Date.now()
    });

    return success(res, "Login successful", {
        accessToken,
        tokenType: "Bearer",
        expiresIn: 900,
        user: {
            id: user.id,
            email: user.email,
            fullName: user.fullName,
            roles: [user.role]
        }
    });
});

app.get(
    `${API_PREFIX}/auth/me`,
    authenticate,
    (req, res) => {
        return success(res, "User profile retrieved", {
            id: req.user.id,
            email: req.user.email,
            fullName: req.user.fullName,
            roles: [req.user.role],
            status: req.user.status
        });
    }
);

// ======================================================
// 2. MEMBERS
// ======================================================

app.get(
    `${API_PREFIX}/members`,
    authenticate,
    allowRoles("FAMILY_ADMIN"),
    (req, res) => {
        const result = members
            .filter((member) => member.status !== "DELETED")
            .map(publicMember);

        return success(res, "Members retrieved", result);
    }
);

app.post(
    `${API_PREFIX}/members`,
    authenticate,
    allowRoles("FAMILY_ADMIN"),
    (req, res) => {
        const {
            familyId,
            memberNumber,
            fullName,
            gender,
            birthDate,
            phoneNumber
        } = req.body;

        if (!familyId || !memberNumber || !fullName) {
            return failure(
                res,
                "familyId, memberNumber and fullName are required",
                "VALIDATION_ERROR",
                400
            );
        }

        const duplicate = members.some(
            (member) =>
                member.familyId === familyId &&
                member.memberNumber === memberNumber &&
                member.status !== "DELETED"
        );

        if (duplicate) {
            return failure(
                res,
                "Member number already exists",
                "DUPLICATE_MEMBER_NUMBER",
                409
            );
        }

        const member = {
            id: createId("MBR"),
            familyId,
            memberNumber,
            fullName,
            gender: gender || null,
            birthDate: birthDate || null,
            phoneNumber: phoneNumber || null,
            status: "ACTIVE",
            qrToken: crypto.randomBytes(24).toString("hex"),
            createdAt: now()
        };

        members.push(member);

        return success(
            res,
            "Member created successfully",
            publicMember(member),
            201
        );
    }
);

app.put(
    `${API_PREFIX}/members/:id`,
    authenticate,
    allowRoles("FAMILY_ADMIN"),
    (req, res) => {
        const member = members.find(
            (item) =>
                item.id === req.params.id &&
                item.status !== "DELETED"
        );

        if (!member) {
            return failure(
                res,
                "Member not found",
                "MEMBER_NOT_FOUND",
                404
            );
        }

        const allowedFields = [
            "memberNumber",
            "fullName",
            "gender",
            "birthDate",
            "phoneNumber",
            "status"
        ];

        for (const field of allowedFields) {
            if (req.body[field] !== undefined) {
                member[field] = req.body[field];
            }
        }

        member.updatedAt = now();

        return success(
            res,
            "Member updated successfully",
            publicMember(member)
        );
    }
);

app.delete(
    `${API_PREFIX}/members/:id`,
    authenticate,
    allowRoles("FAMILY_ADMIN"),
    (req, res) => {
        const member = members.find(
            (item) => item.id === req.params.id &&
                item.status !== "DELETED"
        );

        if (!member) {
            return failure(
                res,
                "Member not found",
                "MEMBER_NOT_FOUND",
                404
            );
        }

        // Soft delete for this mock implementation.
        member.status = "DELETED";
        member.updatedAt = now();

        return res.status(204).send();
    }
);

// ======================================================
// 3. EVENTS
// ======================================================

app.get(
    `${API_PREFIX}/events`,
    authenticate,
    (req, res) => {
        let result = events;

        if (req.user.role === "EVENT_COMMITTEE") {
            result = events.filter(
                (event) => event.committeeIds.includes(req.user.id)
            );
        }

        return success(res, "Events retrieved", result);
    }
);

app.post(
    `${API_PREFIX}/events`,
    authenticate,
    allowRoles("FAMILY_ADMIN"),
    (req, res) => {
        const {
            familyId,
            name,
            description,
            startAt,
            endAt,
            location
        } = req.body;

        if (!familyId || !name || !startAt || !endAt) {
            return failure(
                res,
                "familyId, name, startAt and endAt are required",
                "VALIDATION_ERROR",
                400
            );
        }

        const start = Date.parse(startAt);
        const end = Date.parse(endAt);

        if (!Number.isFinite(start) ||
            !Number.isFinite(end) ||
            end <= start) {
            return failure(
                res,
                "Invalid event date range",
                "INVALID_EVENT_DATE_RANGE",
                422
            );
        }

        const event = {
            id: createId("EVT"),
            familyId,
            name,
            description: description || "",
            startAt,
            endAt,
            location: location || "",
            status: "DRAFT",
            committeeIds: [],
            createdAt: now()
        };

        events.push(event);

        return success(
            res,
            "Event created successfully",
            event,
            201
        );
    }
);

// ======================================================
// 4. ATTENDANCE CHECK-IN
// ======================================================

app.post(
    `${API_PREFIX}/attendance/check-in`,
    authenticate,
    allowRoles("EVENT_COMMITTEE"),
    (req, res) => {
        const { eventId, qrToken } = req.body;

        if (!eventId || !qrToken) {
            return failure(
                res,
                "eventId and qrToken are required",
                "VALIDATION_ERROR",
                400
            );
        }

        const event = events.find(
            (item) => item.id === eventId
        );

        if (!event) {
            return failure(
                res,
                "Event not found",
                "EVENT_NOT_FOUND",
                404
            );
        }

        if (!event.committeeIds.includes(req.user.id)) {
            return failure(
                res,
                "You are not assigned to this event",
                "EVENT_ACCESS_DENIED",
                403
            );
        }

        if (!["PUBLISHED", "ONGOING"].includes(event.status)) {
            return failure(
                res,
                "Event is not accepting attendance",
                "EVENT_NOT_ACTIVE",
                422
            );
        }

        const member = members.find(
            (item) =>
                item.qrToken === qrToken &&
                item.status === "ACTIVE"
        );

        if (!member) {
            return failure(
                res,
                "Invalid QR Code",
                "INVALID_QR_TOKEN",
                422
            );
        }

        const duplicate = attendances.some(
            (item) =>
                item.eventId === eventId &&
                item.memberId === member.id
        );

        if (duplicate) {
            return failure(
                res,
                "Member has already checked in",
                "ATTENDANCE_ALREADY_EXISTS",
                409
            );
        }

        const attendance = {
            id: createId("ATT"),
            eventId,
            memberId: member.id,
            memberName: member.fullName,
            recordedBy: req.user.id,
            checkedInAt: now(),
            status: "PRESENT"
        };

        attendances.push(attendance);

        return success(
            res,
            "Attendance recorded successfully",
            attendance,
            201
        );
    }
);

// ======================================================
// ERROR HANDLING
// ======================================================

app.use((req, res) => {
    return failure(
        res,
        `Route not found: ${req.method} ${req.path}`,
        "ROUTE_NOT_FOUND",
        404
    );
});

app.use((err, req, res, next) => {
    console.error(err);

    return failure(
        res,
        "Internal server error",
        "INTERNAL_SERVER_ERROR",
        500
    );
});

// ======================================================
// START SERVER
// ======================================================

app.listen(PORT, "0.0.0.0", () => {
    console.log("--------------------------------------");
    console.log(" Family Attendance Mock API");
    console.log("--------------------------------------");
    console.log(`Server: http://localhost:${PORT}`);
    console.log(`API: http://localhost:${PORT}${API_PREFIX}`);
    console.log("--------------------------------------");
    console.log("Sample users:");
    console.log("Admin: admin@familyattendance.test");
    console.log("Committee: committee@familyattendance.test");
    console.log("Member: member@familyattendance.test");
    console.log("--------------------------------------");
});
