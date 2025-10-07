# KidNekt Firebase Data Structure

## Overview
This document outlines the optimized Firebase Firestore data structure for the KidNekt application, designed to efficiently handle relationships between schools, staff, parents, and children while maintaining security and performance.

## Collections Structure

### 1. Users Collection (`users`)
Central user management for all user types.

```
users/{userId}
{
  id: string,
  email: string,
  firstName: string,
  lastName: string,
  role: "school_admin" | "staff" | "guardian",
  profileImageUrl?: string,
  phoneNumber?: string,
  isActive: boolean,
  isVerified: boolean,
  createdAt: timestamp,
  updatedAt: timestamp,
  
  // Role-specific data
  schoolId?: string,        // For school_admin and staff
  guardianProfile?: {       // For guardians only
    emergencyContact: string,
    emergencyContactPhone: string,
    address: string,
    preferredLanguage: string
  },
  
  // Notification preferences
  notificationSettings: {
    email: boolean,
    push: boolean,
    sms: boolean,
    eventReminders: boolean,
    absenceAlerts: boolean
  }
}
```

### 2. Schools Collection (`schools`)
School information and management.

```
schools/{schoolId}
{
  id: string,
  name: string,
  province: string,
  address: string,
  contactEmail: string,
  contactPhone: string,
  principalName: string,
  adminUserId: string,
  
  // Statistics (denormalized for performance)
  stats: {
    totalStaff: number,
    totalStudents: number,
    totalGuardians: number,
    lastUpdated: timestamp
  },
  
  // Settings
  settings: {
    allowStaffRequests: boolean,
    requireGuardianApproval: boolean,
    maxStudentsPerClass: number,
    schoolHours: {
      start: string,
      end: string
    }
  },
  
  createdAt: timestamp,
  updatedAt: timestamp,
  isActive: boolean,
  isVerified: boolean
}
```

### 3. Children Collection (`children`)
Student information with parent relationships.

```
children/{childId}
{
  id: string,
  firstName: string,
  lastName: string,
  dateOfBirth: timestamp,
  grade: string,
  schoolId: string,
  
  // Parent/Guardian information
  guardians: [
    {
      userId: string,
      email: string,
      relationship: "parent" | "guardian" | "emergency_contact",
      isPrimary: boolean,
      canPickup: boolean
    }
  ],
  
  // Medical and emergency information
  medicalInfo: {
    allergies?: string,
    medicalConditions?: string,
    medications?: string,
    doctorContact?: string
  },
  
  emergencyContacts: [
    {
      name: string,
      phone: string,
      relationship: string,
      canPickup: boolean
    }
  ],
  
  // Pickup authorization
  authorizedPickupPersons: [
    {
      name: string,
      phone?: string,
      relationship: string,
      photoUrl?: string
    }
  ],
  
  // Academic information
  academicInfo: {
    classroomId?: string,
    teacherId?: string,
    specialNeeds?: string,
    notes?: string
  },
  
  enrollmentDate: timestamp,
  updatedAt: timestamp,
  isActive: boolean,
  profileImageUrl?: string
}
```

### 4. Staff Collection (`staff`)
Staff member information and roles.

```
staff/{staffId}
{
  id: string,
  userId: string,           // Reference to users collection
  schoolId: string,
  
  // Professional information
  role: "teacher" | "administrator" | "support_staff" | "substitute",
  department?: string,
  qualifications: [string],
  experience: string,
  
  // Assignment information
  classrooms: [string],     // Classroom IDs they're assigned to
  subjects: [string],       // Subjects they teach
  
  // Employment details
  employmentType: "full_time" | "part_time" | "substitute",
  startDate: timestamp,
  endDate?: timestamp,
  
  // Permissions
  permissions: {
    canViewAllStudents: boolean,
    canEditStudentInfo: boolean,
    canSendNotifications: boolean,
    canManageEvents: boolean
  },
  
  createdAt: timestamp,
  updatedAt: timestamp,
  isActive: boolean
}
```

### 5. Staff Requests Collection (`staff_requests`)
Pending staff join requests.

```
staff_requests/{requestId}
{
  id: string,
  userId: string,           // User requesting to join
  schoolId: string,
  
  // Request details
  requestedRole: string,
  qualifications: [string],
  experience: string,
  message?: string,
  
  // Status tracking
  status: "pending" | "approved" | "rejected",
  reviewedBy?: string,      // Admin user ID who reviewed
  reviewedAt?: timestamp,
  rejectionReason?: string,
  
  requestDate: timestamp,
  updatedAt: timestamp
}
```

### 6. Events Collection (`events`)
School events and activities.

```
events/{eventId}
{
  id: string,
  schoolId: string,
  createdBy: string,        // Staff user ID
  
  // Event details
  title: string,
  description: string,
  type: "academic" | "sports" | "cultural" | "meeting" | "holiday",
  
  // Timing
  startDate: timestamp,
  endDate: timestamp,
  isAllDay: boolean,
  
  // Targeting
  targetAudience: {
    grades: [string],       // Empty array means all grades
    classrooms: [string],   // Specific classrooms
    isSchoolWide: boolean
  },
  
  // Participation
  requiresRSVP: boolean,
  maxParticipants?: number,
  
  // Attachments and media
  attachments: [
    {
      name: string,
      url: string,
      type: "image" | "document" | "video"
    }
  ],
  
  createdAt: timestamp,
  updatedAt: timestamp,
  isActive: boolean
}
```

### 7. Notifications Collection (`notifications`)
System notifications for users.

```
notifications/{notificationId}
{
  id: string,
  recipientId: string,      // User ID
  senderId?: string,        // User ID of sender
  
  // Content
  title: string,
  message: string,
  type: "event" | "absence" | "emergency" | "general" | "system",
  
  // Metadata
  relatedEntityId?: string, // Event ID, child ID, etc.
  relatedEntityType?: string,
  
  // Status
  isRead: boolean,
  readAt?: timestamp,
  
  // Delivery
  deliveryMethods: {
    push: boolean,
    email: boolean,
    sms: boolean
  },
  
  createdAt: timestamp,
  expiresAt?: timestamp
}
```

### 8. Classrooms Collection (`classrooms`)
Classroom organization and management.

```
classrooms/{classroomId}
{
  id: string,
  schoolId: string,
  
  // Basic info
  name: string,
  grade: string,
  room: string,
  capacity: number,
  
  // Assignment
  primaryTeacherId: string,
  assistantTeacherIds: [string],
  
  // Students
  studentIds: [string],     // Child IDs in this classroom
  
  // Schedule
  schedule: {
    monday: [
      {
        subject: string,
        startTime: string,
        endTime: string,
        teacherId: string
      }
    ],
    // ... other days
  },
  
  createdAt: timestamp,
  updatedAt: timestamp,
  isActive: boolean
}
```

## Subcollections

### User Activity Logs (`users/{userId}/activity_logs`)
Track user actions for audit purposes.

```
{
  id: string,
  action: string,
  entityType: string,
  entityId: string,
  details: object,
  timestamp: timestamp,
  ipAddress?: string
}
```

### Child Attendance (`children/{childId}/attendance`)
Track daily attendance records.

```
{
  id: string,
  date: timestamp,
  status: "present" | "absent" | "late" | "early_dismissal",
  checkInTime?: timestamp,
  checkOutTime?: timestamp,
  notes?: string,
  recordedBy: string,      // Staff user ID
  createdAt: timestamp
}
```

### Event Participants (`events/{eventId}/participants`)
Track event participation and RSVPs.

```
{
  id: string,
  userId: string,          // Guardian user ID
  childId?: string,        // If event is for specific child
  status: "registered" | "attended" | "no_show",
  registeredAt: timestamp,
  attendedAt?: timestamp,
  notes?: string
}
```

## Indexes Required

### Composite Indexes
1. `children`: `schoolId` (ASC), `isActive` (ASC), `grade` (ASC)
2. `children`: `guardians.userId` (ASC), `isActive` (ASC)
3. `staff`: `schoolId` (ASC), `isActive` (ASC), `role` (ASC)
4. `events`: `schoolId` (ASC), `startDate` (DESC), `isActive` (ASC)
5. `notifications`: `recipientId` (ASC), `isRead` (ASC), `createdAt` (DESC)
6. `staff_requests`: `schoolId` (ASC), `status` (ASC), `requestDate` (DESC)

### Single Field Indexes
- `users.email`
- `schools.province`
- `children.parentId` (for backward compatibility)
- `events.type`

## Security Considerations

1. **Role-based access control** through Firebase Security Rules
2. **Data validation** at the database level
3. **Audit logging** for sensitive operations
4. **Encryption** of sensitive fields (medical information)
5. **Regular backups** and disaster recovery procedures

## Performance Optimizations

1. **Denormalization** of frequently accessed data (stats, user names)
2. **Pagination** for large collections
3. **Caching** of static data (school information)
4. **Batch operations** for bulk updates
5. **Offline support** for critical functionality

## Migration Strategy

1. Create new collections alongside existing ones
2. Implement data migration scripts
3. Update application code to use new structure
4. Gradual rollout with feature flags
5. Remove old collections after successful migration